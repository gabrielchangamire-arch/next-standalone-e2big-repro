import { execFileSync } from 'node:child_process'

export const dynamic = 'force-dynamic'

export function GET() {
  const configVar = process.env.__NEXT_PRIVATE_STANDALONE_CONFIG || ''
  const envVarBytes = Buffer.byteLength(configVar)
  try {
    // Any child process works. It inherits process.env by default.
    const out = execFileSync('echo', ['child process ran']).toString().trim()
    return Response.json({ ok: true, envVarBytes, out })
  } catch (err) {
    return Response.json(
      { ok: false, envVarBytes, code: err.code, message: err.message },
      { status: 500 }
    )
  }
}
