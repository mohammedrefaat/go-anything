package main

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"math/big"
	"net/http"
	"os"
	"strconv"
	"strings"
)

var catalog = map[string]int{
	"WIDGET-1": 1500,
	"GADGET-2": 4200,
}

type quoteRequest struct {
	SKU    any    `json:"sku"`
	Qty    any    `json:"qty"`
	Coupon string `json:"coupon"`
}

func writeJSON(w http.ResponseWriter, status int, v any) {
	encoded, err := json.Marshal(v)
	if err != nil {
		http.Error(w, "internal error", http.StatusInternalServerError)
		return
	}
	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("Content-Length", strconv.Itoa(len(encoded)))
	w.WriteHeader(status)
	_, _ = w.Write(encoded)
}

func handleHealth(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		writeJSON(w, http.StatusNotFound, map[string]string{"error": "not found"})
		return
	}
	writeJSON(w, http.StatusOK, map[string]string{
		"status":  "ok",
		"service": "pricing-service",
	})
}

func handleQuote(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		writeJSON(w, http.StatusNotFound, map[string]string{"error": "not found"})
		return
	}
	body, err := io.ReadAll(io.LimitReader(r.Body, 1<<20))
	if err != nil {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "invalid json"})
		return
	}

	var req quoteRequest
	dec := json.NewDecoder(bytes.NewReader(body))
	dec.UseNumber()
	if err := dec.Decode(&req); err != nil {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "invalid json"})
		return
	}
	var trailing any
	if err := dec.Decode(&trailing); err != io.EOF {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "invalid json"})
		return
	}

	sku, ok := req.SKU.(string)
	if !ok || strings.TrimSpace(sku) == "" {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "sku is required"})
		return
	}
	unitPrice, exists := catalog[sku]
	if !exists {
		writeJSON(w, http.StatusNotFound, map[string]string{"error": "unknown sku: " + sku})
		return
	}

	qtyNum, ok := req.Qty.(json.Number)
	if !ok {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "qty must be a positive integer"})
		return
	}
	rawQty := qtyNum.String()
	if strings.ContainsAny(rawQty, ".eE") {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "qty must be a positive integer"})
		return
	}
	qtyBig, ok := new(big.Int).SetString(rawQty, 10)
	if !ok || qtyBig.Sign() <= 0 {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "qty must be a positive integer"})
		return
	}

	subtotal := new(big.Int).Mul(big.NewInt(int64(unitPrice)), qtyBig)
	discount := big.NewInt(0)
	if req.Coupon == "SAVE10" {
		discount = new(big.Int).Quo(subtotal, big.NewInt(10))
	}
	total := new(big.Int).Sub(subtotal, discount)

	writeJSON(w, http.StatusOK, map[string]any{
		"sku":              sku,
		"qty":              json.RawMessage(qtyBig.String()),
		"unit_price_cents": unitPrice,
		"discount_cents":   json.RawMessage(discount.String()),
		"total_cents":      json.RawMessage(total.String()),
	})
}

func main() {
	port := os.Getenv("PORT")
	if port == "" {
		port = "8082"
	}
	mux := http.NewServeMux()
	mux.HandleFunc("/health", handleHealth)
	mux.HandleFunc("/quote", handleQuote)
	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		writeJSON(w, http.StatusNotFound, map[string]string{"error": "not found"})
	})

	addr := "127.0.0.1:" + port
	fmt.Printf("Go pricing-service listening on http://%s\n", addr)
	if err := http.ListenAndServe(addr, mux); err != nil {
		fmt.Fprintf(os.Stderr, "server error: %v\n", err)
		os.Exit(1)
	}
}
