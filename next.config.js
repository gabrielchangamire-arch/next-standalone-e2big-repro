// The standalone server.js copies this whole config, serialized as JSON,
// into the environment variable __NEXT_PRIVATE_STANDALONE_CONFIG.
// Every child process inherits it. On Linux, one environment string
// longer than 128 KiB (MAX_ARG_STRLEN) makes execve fail with E2BIG.
//
// Here a large `env` entry pushes the config past that limit, the same
// way a big JSON file imported into next.config.js would.
const KEY_COUNT = Number(process.env.KEY_COUNT || 6000)

const flags = {}
for (let i = 0; i < KEY_COUNT; i++) {
  flags[`feature_flag_${i}`] = i % 2 === 0
}

/** @type {import('next').NextConfig} */
module.exports = {
  output: 'standalone',
  env: {
    FEATURE_FLAGS: JSON.stringify(flags),
  },
}
