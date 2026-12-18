// Dial-code matching for PhoneInput international mode.
// countries: [{ code, dial }] with dial stored as digits (no leading +).

export function internationalDigits(raw) {
  const text = String(raw ?? "").trim()
  if (text.startsWith("+")) return text.slice(1).replace(/\D/g, "")
  if (text.startsWith("00")) return text.slice(2).replace(/\D/g, "")
  return null
}

export function longestDial(digits, dials) {
  let best = ""
  dials.forEach((dial) => {
    if (!dial || !digits.startsWith(dial)) return
    if (dial.length > best.length) best = dial
  })
  return best || null
}

// True when another country code is longer and still matches the digits typed so far.
export function dialCouldGrow(digits, dial, dials) {
  return dials.some((other) => other.length > dial.length && other.startsWith(digits))
}

export function chooseCode(codes, { current, preferred } = {}) {
  if (!codes.length) return null
  if (codes.length === 1) return codes[0]
  if (current && codes.includes(current)) return current

  const preferredList = Array.isArray(preferred) ? preferred : []
  for (const code of preferredList) {
    if (codes.includes(code)) return code
  }

  return codes[0]
}

export function stripDial(raw, dial) {
  const text = String(raw ?? "").trim()
  let body = text
  if (body.startsWith("+")) body = body.slice(1)
  else if (body.startsWith("00")) body = body.slice(2)

  let seen = 0
  let index = 0
  while (index < body.length && seen < dial.length) {
    if (/\d/.test(body[index])) seen += 1
    index += 1
  }

  return body.slice(index).replace(/^[\s().-]+/, "")
}

// Returns { code, dial, national } when a leading + or 00 should select a country.
// Typed input waits until a digit follows the code and no longer code could still match.
// A paste commits as soon as a code matches.
export function rewriteInternational(raw, countries, { current, preferred, pasted } = {}) {
  const digits = internationalDigits(raw)
  if (digits == null || digits === "") return null

  const list = Array.isArray(countries) ? countries : []
  const dials = list.map((country) => country.dial).filter(Boolean)
  const dial = longestDial(digits, dials)
  if (!dial) return null

  const rest = digits.slice(dial.length)
  if (!pasted && (rest.length === 0 || dialCouldGrow(digits, dial, dials))) return null

  const codes = list.filter((country) => country.dial === dial).map((country) => country.code)
  const code = chooseCode(codes, { current, preferred })
  if (!code) return null

  return { code, dial, national: stripDial(raw, dial) }
}
