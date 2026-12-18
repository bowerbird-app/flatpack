const test = require("node:test")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")
const vm = require("node:vm")

function loadPhoneNumber() {
  const filePath = path.join(__dirname, "..", "..", "app", "javascript", "flat_pack", "phone_number.js")
  const source = fs.readFileSync(filePath, "utf8").replaceAll("export function ", "function ")
  const context = { module: { exports: {} } }
  vm.runInNewContext(
    `${source}\nmodule.exports = { internationalDigits, longestDial, dialCouldGrow, chooseCode, stripDial, rewriteInternational }\n`,
    context,
    { filename: filePath }
  )
  return context.module.exports
}

const { internationalDigits, longestDial, chooseCode, stripDial, rewriteInternational } = loadPhoneNumber()

const countries = [
  { code: "AU", dial: "61" },
  { code: "NZ", dial: "64" },
  { code: "US", dial: "1" },
  { code: "CA", dial: "1" },
  { code: "BS", dial: "1242" },
  { code: "GB", dial: "44" }
]

test("international digits keep numbers that do not start with + or 00", () => {
  assert.equal(internationalDigits("0412 345 678"), null)
  assert.equal(internationalDigits("+61 412"), "61412")
  assert.equal(internationalDigits("0061412"), "61412")
})

test("longest dial prefers the longer shared prefix", () => {
  assert.equal(longestDial("61412345678", countries.map((country) => country.dial)), "61")
  assert.equal(longestDial("12425551212", countries.map((country) => country.dial)), "1242")
  assert.equal(longestDial("14155551212", countries.map((country) => country.dial)), "1")
})

test("shared +1 keeps the current country, then a preferred country, then the first match", () => {
  assert.equal(chooseCode(["US", "CA"], { current: "CA", preferred: ["AU", "US"] }), "CA")
  assert.equal(chooseCode(["US", "CA"], { current: "AU", preferred: ["NZ", "US", "GB"] }), "US")
  assert.equal(chooseCode(["CA", "US"], { current: "AU", preferred: ["NZ"] }), "CA")
})

test("strip keeps the national number after the dial prefix", () => {
  assert.equal(stripDial("+61 412 345 678", "61"), "412 345 678")
  assert.equal(stripDial("0061 412 345 678", "61"), "412 345 678")
  assert.equal(stripDial("+61412345678", "61"), "412345678")
})

test("a paste of +61 selects Australia and strips the prefix", () => {
  const result = rewriteInternational("+61 412 345 678", countries, {
    current: "US",
    preferred: ["AU", "NZ", "US", "GB"],
    pasted: true
  })

  assert.equal(result.code, "AU")
  assert.equal(result.dial, "61")
  assert.equal(result.national, "412 345 678")
})

test("typing a partial +1 does not switch country while a longer code could still match", () => {
  assert.equal(rewriteInternational("+1", countries, { current: "AU", preferred: ["US"], pasted: false }), null)
  assert.equal(rewriteInternational("+12", countries, { current: "AU", preferred: ["US"], pasted: false }), null)
})

test("a full +1 number keeps the current +1 country", () => {
  const result = rewriteInternational("+1 415 555 1212", countries, {
    current: "CA",
    preferred: ["AU", "US"],
    pasted: false
  })

  assert.equal(result.code, "CA")
  assert.equal(result.national, "415 555 1212")
})

test("a number without + or 00 leaves the country alone", () => {
  assert.equal(rewriteInternational("0412345678", countries, { current: "AU", pasted: true }), null)
})
