package main

import (
	"embed"
	"fmt"
	"io/fs"
	"log"
	"net/http"
)

//go:embed templates/*
var templateFS embed.FS

//go:embed static/*
var staticFS embed.FS

func main() {
	mux := http.NewServeMux()

	mux.HandleFunc("GET /", handleIndex(templateFS))

	staticSub, _ := fs.Sub(staticFS, "static")
	mux.Handle("GET /static/", http.StripPrefix("/static/", http.FileServerFS(staticSub)))

	addr := ":8081"
	fmt.Printf("cask server running at http://localhost%s\n", addr)
	log.Fatal(http.ListenAndServe(addr, mux))
}
