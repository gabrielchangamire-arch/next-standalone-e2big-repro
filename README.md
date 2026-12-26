# Next.js standalone: child processes fail with `spawn E2BIG`

Minimal reproduction for [vercel/next.js#80663](https://github.com/vercel/next.js/issues/80663), tested with Next.js 16.5.3 on Linux.

## What happens

With `output: 'standalone'`, the generated `.next/standalone/server.js` sets:

```js
process.env.__NEXT_PRIVATE_STANDALONE_CONFIG = JSON.stringify(nextConfig)
```

Every child process inherits `process.env`, so the whole serialized config is passed to `execve` as one environment string. Linux rejects any single argument or environment string longer than 128 KiB (`MAX_ARG_STRLEN`, 131072 bytes) with `E2BIG`, even when the total stays far below `ARG_MAX` (2 MiB here). Once the config is that big, every `spawn`, `exec` or `execFile` in the app fails.

## Run it

On Linux, with Node.js 20 or newer:

```bash
npm ci
./repro.sh
```

Or anywhere with Docker:

```bash
docker build -t next-e2big-repro .
docker run --rm next-e2big-repro
```

## Expected output

```
Linux limits: ARG_MAX=2097152 bytes total, 131072 bytes (128 KiB) per string
== KEY_COUNT=500
{"ok":true,"envVarBytes":20177,"out":"child process ran"}
== KEY_COUNT=6000
{"ok":false,"envVarBytes":170927,"code":"E2BIG","message":"spawnSync echo E2BIG"}
```

The failure starts right at the 128 KiB line: a 129,677-byte config still spawns, and a 132,427-byte config fails (`KEY_COUNT=4500` and `KEY_COUNT=4600`).

## Files

- `next.config.js`: standalone output, plus a large `env` value (a JSON string of feature flags) sized by `KEY_COUNT`.
- `app/spawn/route.js`: runs `echo` with `execFileSync` and reports the size of `__NEXT_PRIVATE_STANDALONE_CONFIG`.
- `repro.sh`: builds and checks a small config and a large one.

## Notes

- The issue's original example used thousands of `redirects`. On 16.5.3 the `redirects()` function is no longer part of the serialized config, so redirects alone don't trigger this anymore. Any other large serializable config value still does.
- `next start` without standalone output doesn't set this variable.
