package main

import (
	"archive/zip"
	"bytes"
	_ "embed"
	"fmt"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
)

//go:embed payload.zip
var payload []byte

func extractZip(data []byte, dest string) error {
	zr, err := zip.NewReader(bytes.NewReader(data), int64(len(data)))
	if err != nil {
		return err
	}
	dest = filepath.Clean(dest)
	for _, f := range zr.File {
		target := filepath.Join(dest, f.Name)
		if target != dest && !strings.HasPrefix(target, dest+string(os.PathSeparator)) {
			return fmt.Errorf("invalid path in payload: %s", f.Name)
		}
		if f.FileInfo().IsDir() {
			if err := os.MkdirAll(target, 0755); err != nil {
				return err
			}
			continue
		}
		if err := os.MkdirAll(filepath.Dir(target), 0755); err != nil {
			return err
		}
		src, err := f.Open()
		if err != nil {
			return err
		}
		dst, err := os.Create(target)
		if err != nil {
			src.Close()
			return err
		}
		_, copyErr := io.Copy(dst, src)
		src.Close()
		dst.Close()
		if copyErr != nil {
			return copyErr
		}
	}
	return nil
}

func main() {
	fmt.Println("Codex Windows Installer")
	fmt.Println("Extracting files, please wait...")

	tempDir, err := os.MkdirTemp("", "CodexSetup-")
	if err != nil {
		fmt.Println("ERROR: cannot create temp directory:", err)
		os.Exit(1)
	}
	defer os.RemoveAll(tempDir)

	if err := extractZip(payload, tempDir); err != nil {
		fmt.Println("ERROR: cannot extract payload:", err)
		os.Exit(1)
	}

	args := append([]string{"/c", "install.cmd"}, os.Args[1:]...)
	cmd := exec.Command("cmd", args...)
	cmd.Dir = tempDir
	cmd.Stdin = os.Stdin
	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr

	if err := cmd.Run(); err != nil {
		if exitErr, ok := err.(*exec.ExitError); ok {
			os.Exit(exitErr.ExitCode())
		}
		fmt.Println("ERROR: installer failed:", err)
		os.Exit(1)
	}
}
