SHELL := /bin/bash
LESSON ?= 2

.PHONY: cluster bootstrap verify verify-all lint clean prereqs
cluster:
	bash scripts/cluster.sh
bootstrap:
	bash bootstrap/argocd-install.sh
	bash scripts/root-app.sh
verify:
	bash scripts/verify-lesson.sh "$(LESSON)"
verify-all:
	bash scripts/verify-all.sh
lint:
	bash scripts/lint.sh
clean:
	bash scripts/clean.sh
prereqs:
	bash scripts/check-prereqs.sh
