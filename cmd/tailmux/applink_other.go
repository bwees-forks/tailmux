//go:build !darwin

package main

// The menu bar app is macOS only.

const appName = "tailmux.app"

func syncApplicationsApp(bool) (string, bool, error) { return "", false, nil }
