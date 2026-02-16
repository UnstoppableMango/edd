GO        ?= go
GOMOD2NIX ?= $(GO) tool gomod2nix
GOLANGCI  ?= $(GO) tool golangci-lint
GINKGO    ?= $(GO) tool ginkgo
NIX       ?= nix
WATCHEXEC ?= watchexec

GO_SRC ?= $(shell find . -name '*.go')

test:
	$(GINKGO) -r

deps tidy: go.sum gomod2nix.toml

check:
	$(NIX) flake check

lint:
	$(GOLANGCI) run

watch:
	$(WATCHEXEC) -e go -- $(MAKE) test

cover: coverprofile.out
	$(GO) tool cover -func=$<

update:
	$(NIX) flake update

clean:
	find . -type f -name '*cover*' -delete

go.sum: go.mod ${GO_SRC}
	$(GO) mod tidy
	@touch $@

gomod2nix.toml: go.mod go.sum
	$(GOMOD2NIX)

result: ${GO_SRC}
	$(NIX) build

coverprofile.out: ${GO_SRC}
	$(GINKGO) -r -cover
