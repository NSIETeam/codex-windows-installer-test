package main

import (
	"archive/zip"
	"bytes"
	"os"
	"path/filepath"
	"testing"
)

func makeZip(t *testing.T, files map[string]string) []byte {
	t.Helper()
	var buf bytes.Buffer
	zw := zip.NewWriter(&buf)
	for name, body := range files {
		w, err := zw.Create(name)
		if err != nil {
			t.Fatal(err)
		}
		if _, err := w.Write([]byte(body)); err != nil {
			t.Fatal(err)
		}
	}
	if err := zw.Close(); err != nil {
		t.Fatal(err)
	}
	return buf.Bytes()
}

func TestExtractZip(t *testing.T) {
	data := makeZip(t, map[string]string{
		"a.txt":     "alpha",
		"sub/b.txt": "beta",
	})
	dir := t.TempDir()
	if err := extractZip(data, dir); err != nil {
		t.Fatal(err)
	}
	for name, want := range map[string]string{
		"a.txt":     "alpha",
		"sub/b.txt": "beta",
	} {
		got, err := os.ReadFile(filepath.Join(dir, name))
		if err != nil {
			t.Fatal(err)
		}
		if string(got) != want {
			t.Fatalf("%s = %q, want %q", name, got, want)
		}
	}
}

func TestExtractZipRejectsTraversal(t *testing.T) {
	data := makeZip(t, map[string]string{"../evil.txt": "bad"})
	if err := extractZip(data, t.TempDir()); err == nil {
		t.Fatal("expected traversal to be rejected")
	}
}
