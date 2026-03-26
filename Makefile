.PHONY: help install test clean format lint

help:  ## Show this help message
	@echo "Available targets:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'

install:  ## Install dependencies
	pip install -r requirements.txt

install-chinese:  ## Install Chinese language dependencies
	pip install jieba hanlp

install-allennlp:  ## Install AllenNLP dependencies (Python 3.9-3.10 only)
	pip install allennlp allennlp-models "torch>=1.7.0,<1.13.0"

test:  ## Run tests
	pytest tests/ -v

test-cov:  ## Run tests with coverage
	pytest tests/ --cov=causal_narrative --cov-report=html --cov-report=term

format:  ## Format code with black and isort
	black causal_narrative/ tests/
	isort causal_narrative/ tests/

lint:  ## Run linters
	black --check causal_narrative/ tests/
	isort --check-only causal_narrative/ tests/
	flake8 causal_narrative/ tests/ --max-line-length=100

clean:  ## Clean cache and temp files
	rm -rf .pytest_cache/
	rm -rf .coverage
	rm -rf htmlcov/
	find . -type d -name __pycache__ -exec rm -rf {} +
	find . -type f -name "*.pyc" -delete

spacy-download:  ## Download spaCy model
	python -m spacy download en_core_web_sm

allennlp-download:  ## Download AllenNLP model (Python 3.9-3.10 only)
	python download_allennlp_model.py

jupyter:  ## Start Jupyter notebook
	jupyter notebook notebooks/

pre-commit-install:  ## Install pre-commit hooks
	pre-commit install

pre-commit-run:  ## Run pre-commit on all files
	pre-commit run --all-files
