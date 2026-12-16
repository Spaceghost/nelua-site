# Neruby project site

The [public page](https://spacegho.st/neruby/) uses a dedicated Cloudflare static-assets Worker. The two routes in `wrangler.toml` cover the project path and its descendants.

The zone's Single Redirect in `bare-path-redirect.json` handles query strings on the bare path before Worker route matching. For example, `/neruby?workload=startup` redirects to `/neruby/?workload=startup`. It is installed once in the existing `http_request_dynamic_redirect` ruleset.

Build and check from this directory with Python 3.

```sh
python3 -m unittest
python3 build.py
python3 -m http.server 8000 --directory build/site
```

Open `http://localhost:8000/neruby/`. The generated HTML contains every benchmark table. JavaScript adds filtering, shareable workload URLs and the copy button.

The dated JSON in `assets/` holds the release measurements, raw timing samples, engine versions and RubySpec counts. Hosted timings use nanoseconds per call. Standalone timings use milliseconds per process. A rejected engine has a reason and no timing. The build derives the chart values and headline ratio from this snapshot.

To publish a verified change, dispatch the **Publish Neruby site** workflow on `main`. For a local deployment using the repository's installed dependencies and a Cloudflare account with access to the project routes, run `../node_modules/.bin/wrangler deploy --config wrangler.toml` from this directory.
