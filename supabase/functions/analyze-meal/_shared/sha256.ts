/// SHA-256 hex digest of a byte buffer. Used as the `ai_jobs.input_sha256`
/// cache key — same photo bytes for the same user means a cache hit.
export async function sha256Hex(bytes: Uint8Array): Promise<string> {
  const buf = await crypto.subtle.digest('SHA-256', bytes);
  return [...new Uint8Array(buf)]
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}
