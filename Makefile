# Run lint and test.
default: check

# Run all tests.
test:
	go test -race ./...

# Run go vet and check for available modernizations.
lint:
	go vet ./...
	go fix -diff ./...
	test -z "$$(gofmt -l .)" || (echo "gofmt needed on:"; gofmt -l .; exit 1)

# Run lint and test.
check: lint test

# Recreate the demo gifs.
demo: .github/demo-light.gif .github/demo-dark.gif

.github/demo-light.gif: THEME = Github
.github/demo-dark.gif: THEME = GitHub Dark
.github/demo-%.gif: .github/demo.tape $(wildcard *.go)
	{ echo 'Set Theme "$(THEME)"'; cat $<; } | go run charm.land/vhs/v2@v2.0.0 -q -o $@

# Recreate the demo gifs and preview them (animated) with Quick Look.
open-demo: demo
	qlmanage -p .github/demo-light.gif .github/demo-dark.gif >/dev/null 2>&1

# Remove a target if its recipe fails, so a partial gif isn't left
# behind looking up to date.
.DELETE_ON_ERROR:

.PHONY: default test lint check demo open-demo
