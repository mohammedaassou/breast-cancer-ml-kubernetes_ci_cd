# Repository Guidelines

## Project structure and module organization

This Kubernetes teaching project serves breast-cancer classification and regression models. It is an educational demonstration, not a medical tool.

- `app/trainer/train.py` trains scikit-learn models and uploads artifacts to MinIO.
- `app/api/main.py` provides FastAPI predictions, health probes, and Redis caching.
- `app/front/app.py` provides the Streamlit interface.
- Each application directory contains its own Dockerfile and pinned `requirements.txt`.
- `k8s/` contains numbered deployment manifests, version upgrades, and load-generation exercises. `k8s/pannes/` contains intentional failure scenarios.
- `scripts/` contains Bash and PowerShell build and smoke-test helpers.

Model artifacts are generated during training; the dataset comes from scikit-learn. There is no separate assets or tests directory.

## Build, test, and development commands

Run commands from the repository root. Install Docker, Minikube, and kubectl first, and start Minikube.

- `bash scripts/build-images.sh`: build trainer, frontend, and API versions 1.0/2.0; load images into Minikube.
- `kubectl apply -f k8s/02-configmaps.yaml -f k8s/03-minio.yaml`: configure the stack and deploy MinIO after provisioning Secrets.
- `kubectl apply -f k8s/04-train-job-v1.yaml`: run initial training after MinIO becomes ready.
- `kubectl wait --for=condition=complete job/bc-train-v1 --timeout=600s`: confirm training completion before deploying Redis, API, and frontend manifests 05–07.
- `kubectl port-forward svc/bc-api 8000:8000`: expose the API locally.
- `BASE=http://localhost:8000 bash scripts/test-api.sh`: exercise API information, predictions, and statistics; supply `API_KEY` through the environment.

Apply exercise and upgrade manifests individually. Avoid applying all of `k8s/` indiscriminately.

## Coding style and naming conventions

Use four-space Python indentation, `snake_case` functions, and uppercase configuration constants. Preserve existing YAML indentation and numbered filenames. Keep dependencies in the relevant application's requirements file. No formatter or linter is configured.

## Testing guidelines

The smoke scripts print responses without asserting correctness. Check status codes and payloads explicitly. No unit-test framework or coverage threshold is configured. Add dedicated `test_<feature>.py` files for new behavior, separate substantial fixtures, and mock MinIO/Redis boundaries. Document the test runner and command when introducing tests.

## Commit and pull request guidelines

This checkout has no `.git` directory, so commit conventions cannot be inferred. Use concise, imperative subjects. Describe behavior changes, affected manifests, validation results, and configuration requirements in pull requests; include screenshots for UI changes and link relevant issues. Validate `.github/workflows/` before relying on CI/CD: the current files contain embedded explanatory text.

## Security and configuration

Keep real credentials out of manifests, commits, and logs. Provision Kubernetes Secrets separately. Use ConfigMaps for non-sensitive settings, and preserve intentional failure scenarios.
