const test = require('node:test')
const assert = require('node:assert/strict')
const fs = require('node:fs')
const path = require('node:path')
const vm = require('node:vm')

function loadController(sandbox) {
  const filePath = path.join(__dirname, '..', '..', 'app', 'javascript', 'flat_pack', 'controllers', 'page_nav_controller.js')
  const source = fs.readFileSync(filePath, 'utf8')
  const transformedSource = source
    .replace('import { Controller } from "@hotwired/stimulus"', 'class Controller {}')
    .replace('export default class extends Controller', 'class PageNavController extends Controller') + '\nmodule.exports = PageNavController\n'

  vm.runInNewContext(transformedSource, sandbox, { filename: filePath })
  return sandbox.module.exports
}

function build({
  historyLength = 2,
  referrer = '',
  fallbackUrl = '',
  origin = 'https://studio.test',
  reload = false,
  turbo = undefined,
  historyState = { turbo: { restorationIdentifier: 'first', restorationIndex: 0 } },
  href = null,
  tagName = 'BUTTON'
} = {}) {
  const calls = []
  const listeners = {}
  const event = {
    metaKey: false,
    ctrlKey: false,
    shiftKey: false,
    altKey: false,
    button: 0,
    currentTarget: {
      tagName,
      getAttribute(name) {
        return name === 'href' ? href : null
      }
    },
    preventDefault() {
      calls.push('preventDefault')
    }
  }
  const sandbox = {
    module: { exports: {} },
    exports: {},
    URL,
    window: {
      history: {
        length: historyLength,
        state: historyState,
        back() {
          calls.push('history.back')
        }
      },
      location: {
        origin,
        assign(url) {
          calls.push(['assign', url])
        }
      },
      Turbo: turbo
    },
    document: {
      referrer,
      addEventListener(name, handler) {
        listeners[name] = handler
      }
    }
  }
  sandbox.globalThis = sandbox

  const ControllerClass = loadController(sandbox)
  const controller = new ControllerClass()
  controller.fallbackUrlValue = fallbackUrl
  controller.reloadValue = reload
  return {
    controller,
    event,
    calls,
    visit() {
      listeners['turbo:visit']?.()
    }
  }
}

test('history length of 1 or less visits the fallback', () => {
  for (const historyLength of [0, 1]) {
    const { controller, event, calls } = build({
      historyLength,
      referrer: '',
      fallbackUrl: '/demo/page_nav'
    })

    controller.back(event)

    assert.deepEqual(calls, ['preventDefault', ['assign', '/demo/page_nav']])
  }
})

test('history length of 1 or less calls history.back when there is no fallback', () => {
  const { controller, event, calls } = build({
    historyLength: 1,
    referrer: 'https://studio.test/demo',
    fallbackUrl: ''
  })

  controller.back(event)

  assert.deepEqual(calls, ['preventDefault', 'history.back'])
})

test('a cross-origin referrer visits the fallback', () => {
  const { controller, event, calls } = build({
    historyLength: 4,
    referrer: 'https://other.test/start',
    fallbackUrl: '/demo/page_nav'
  })

  controller.back(event)

  assert.deepEqual(calls, ['preventDefault', ['assign', '/demo/page_nav']])
})

test('a cross-origin referrer calls history.back when there is no fallback', () => {
  const { controller, event, calls } = build({
    historyLength: 4,
    referrer: 'https://other.test/start',
    fallbackUrl: ''
  })

  controller.back(event)

  assert.deepEqual(calls, ['preventDefault', 'history.back'])
})

test('an empty referrer on a first landing in an existing tab does not call history.back when a fallback exists', () => {
  const { controller, event, calls } = build({
    historyLength: 3,
    referrer: '',
    fallbackUrl: '/demo/page_nav'
  })

  controller.back(event)

  assert.deepEqual(calls, ['preventDefault', ['assign', '/demo/page_nav']])
})

test('an empty referrer on a first landing lets an href fall through', () => {
  const { controller, event, calls } = build({
    historyLength: 3,
    referrer: '',
    href: '/demo/page_nav',
    tagName: 'A'
  })

  controller.back(event)

  assert.deepEqual(calls, [])
})

test('a same-origin referrer with history calls history.back', () => {
  const { controller, event, calls } = build({
    historyLength: 2,
    referrer: 'https://studio.test/demo/page_nav',
    fallbackUrl: '/demo/page_nav'
  })

  controller.back(event)

  assert.deepEqual(calls, ['preventDefault', 'history.back'])
})

test('a referrer that is not a URL visits the fallback', () => {
  const { controller, event, calls } = build({
    historyLength: 4,
    referrer: 'not a url',
    fallbackUrl: '/demo/page_nav'
  })

  controller.back(event)

  assert.deepEqual(calls, ['preventDefault', ['assign', '/demo/page_nav']])
})

test('a Turbo visit after a blank-referrer landing counts as in-app history', () => {
  const built = build({
    historyLength: 3,
    referrer: '',
    fallbackUrl: '/demo/page_nav'
  })

  built.visit()
  built.controller.back(built.event)

  assert.deepEqual(built.calls, ['preventDefault', 'history.back'])
})

test('reload clears the Turbo cache before history.back', () => {
  const cacheCalls = []
  const { controller, event, calls } = build({
    historyLength: 2,
    referrer: 'https://studio.test/demo/page_nav',
    reload: true,
    turbo: {
      cache: {
        clear() {
          cacheCalls.push('clear')
        }
      }
    }
  })

  controller.back(event)

  assert.deepEqual(cacheCalls, ['clear'])
  assert.deepEqual(calls, ['preventDefault', 'history.back'])
})

test('modified clicks pass through', () => {
  for (const key of ['metaKey', 'ctrlKey', 'shiftKey', 'altKey']) {
    const { controller, event, calls } = build({
      historyLength: 2,
      referrer: 'https://studio.test/demo/page_nav',
      href: '/demo/page_nav',
      tagName: 'A'
    })
    event[key] = true

    controller.back(event)

    assert.deepEqual(calls, [])
  }

  const middle = build({
    historyLength: 2,
    referrer: 'https://studio.test/demo/page_nav',
    href: '/demo/page_nav',
    tagName: 'A'
  })
  middle.event.button = 1
  middle.controller.back(middle.event)
  assert.deepEqual(middle.calls, [])
})

test('no in-app history falls through on an href without a hard reload', () => {
  const { controller, event, calls } = build({
    historyLength: 4,
    referrer: 'https://other.test/start',
    href: '/demo/page_nav',
    tagName: 'A',
    fallbackUrl: '/demo/other'
  })

  controller.back(event)

  assert.deepEqual(calls, [])
})

test('fallbackUrl uses Turbo.visit when Turbo is present', () => {
  const visits = []
  const { controller, event, calls } = build({
    historyLength: 1,
    referrer: '',
    fallbackUrl: '/demo/page_nav',
    turbo: {
      visit(url) {
        visits.push(url)
      }
    }
  })

  controller.back(event)

  assert.deepEqual(calls, ['preventDefault'])
  assert.deepEqual(visits, ['/demo/page_nav'])
})

test('fallbackUrl uses location.assign when Turbo is absent', () => {
  const { controller, event, calls } = build({
    historyLength: 1,
    referrer: '',
    fallbackUrl: '/demo/page_nav'
  })

  controller.back(event)

  assert.deepEqual(calls, ['preventDefault', ['assign', '/demo/page_nav']])
})

test('Turbo history.state on first load is not in-app history', () => {
  const { controller, event, calls } = build({
    historyLength: 4,
    referrer: '',
    fallbackUrl: '/demo/page_nav',
    historyState: { turbo: { restorationIdentifier: 'abc', restorationIndex: 0 } }
  })

  controller.back(event)

  assert.deepEqual(calls, ['preventDefault', ['assign', '/demo/page_nav']])
})
