.PHONY: build test test-cov vet staticcheck fmt fmt-check ci clean

VERSION := $(shell git describe --tags --dirty --always 2>/dev/null || echo dev)

build:
	go build -ldflags "-X main.version=$(VERSION)" -o lsmac ./cmd/lsmac

test:
	go test -race ./...

test-cov:
	go test -race -coverprofile=coverage.out ./...
	go tool cover -func=coverage.out

vet:
	go vet ./...

# Pinned to the version ci.yml installs.
staticcheck:
	go run honnef.co/go/tools/cmd/staticcheck@v0.8.2 ./...

fmt:
	gofmt -w .

fmt-check:
	@unformatted="$$(gofmt -l .)"; \
	if [ -n "$$unformatted" ]; then \
		echo "These files are not gofmt-clean:"; \
		echo "$$unformatted"; \
		exit 1; \
	fi

ci: fmt-check vet staticcheck test build

clean:
	rm -f lsmac coverage.out
