# llama.cpp Download Metrics Dashboard

A static dashboard tracking [llama.cpp release-binary downloads](https://github.com/ggml-org/llama.cpp/releases), focused on the OpenVINO builds.

### 📊 Explore the Live Dashboard: https://ravi9.github.io/llamacpp-metrics/
* **Metrics Tracked:** Downloads by Backend; Downloads by OpenVINO Version; OpenVINO Downloads by Release Date; Downloads by Release Build; OpenVINO Downloads by Year

> **Note**: Additional downloads also occur via [Docker containers](https://github.com/ggml-org/llama.cpp/pkgs/container/llama.cpp/versions?filters%5Bversion_type%5D=tagged). Including Docker download metrics is work in progress.

---

## How it works

A daily GitHub Actions workflow enumerates llama.cpp releases via the GitHub API, merges them into `data/raw/releases.json` (a release GitHub no longer lists keeps its last stored counts), and aggregates them with `jq` into a flat `metrics.json`. The `index.html` file uses vanilla JS + Chart.js to render the final graphics, styled by a Tailwind CSS file that CI builds. Only `index.html`, `metrics.json` and `styles.css` are published to GitHub Pages.

---

## Run locally

```bash
git clone https://github.com/ravi9/llamacpp-metrics.git
cd llamacpp-metrics

# 1. collect releases (needs network) → merged into data/raw/releases.json
scripts/collect-releases.sh
# GITHUB_TOKEN is optional. Without it GitHub lists only the newest 1,000 releases (10,000 with
# a token); older releases keep the download counts already stored in data/raw/releases.json.
# For a full refresh, pass a token. It needs no scopes (public data, read-only):
# GITHUB_TOKEN=$(gh auth token) scripts/collect-releases.sh

# 2. aggregate raw data → metrics.json
scripts/aggregate.sh

# 3. build the CSS (Tailwind v3, same version and config as CI) → styles.css
npx tailwindcss@3.4.17 -c tailwind.config.js -o styles.css

# 4. serve (any static server)
python3 -m http.server 8000   # then open http://localhost:8000
```

Run the aggregation tests (no network): `test/assert-aggregation.sh`

---

- [OpenVINO Docs](https://docs.openvino.ai/)
- [LlamaCPP OpenVINO Backend Docs](https://github.com/ggml-org/llama.cpp/blob/master/docs/backend/OPENVINO.md)
- [LlamaCPP OpenVINO Backend Developer Guide](https://github.com/ravi9/llamacpp-ov-dev-guide/tree/main)

---

## License

Licensed under the [Apache License 2.0](LICENSE).