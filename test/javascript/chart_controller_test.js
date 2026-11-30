const test = require('node:test')
const assert = require('node:assert/strict')
const fs = require('node:fs')
const path = require('node:path')
const vm = require('node:vm')

function loadChartController(overrides = {}) {
  const filePath = path.join(__dirname, '..', '..', 'app', 'javascript', 'flat_pack', 'controllers', 'chart_controller.js')
  const source = fs.readFileSync(filePath, 'utf8')
  const transformedSource = source
    .replace('import { Controller } from "@hotwired/stimulus"', 'class Controller {}')
    .replace('export default class extends Controller', 'class ChartController extends Controller') + '\nmodule.exports = ChartController\n'

  const context = {
    module: { exports: {} },
    exports: {},
    Intl,
    ...overrides
  }

  vm.runInNewContext(transformedSource, context, { filename: filePath })

  return context.module.exports
}

function buildController() {
  const createdElements = []
  const canvasContext = {
    fillStyle: '',
    clearRect() {},
    fillRect() {},
    getImageData() {
      if (this.fillStyle === 'oklch(0.3211 0 0)') {
        return { data: [52, 52, 52, 255] }
      }

      if (this.fillStyle === 'transparent') {
        return { data: [0, 0, 0, 0] }
      }

      const rgbMatch = this.fillStyle.match(/^rgba?\((\d+),\s*(\d+),\s*(\d+)(?:,\s*([\d.]+))?\)$/)
      if (rgbMatch) {
        const alpha = rgbMatch[4] ? Math.round(Number(rgbMatch[4]) * 255) : 255
        return {
          data: [Number(rgbMatch[1]), Number(rgbMatch[2]), Number(rgbMatch[3]), alpha]
        }
      }

      return { data: [20, 40, 60, 255] }
    }
  }

  const document = {
    documentElement: { lang: 'en' },
    createElement(tagName) {
      if (tagName === 'canvas') {
        return {
          getContext() {
            return canvasContext
          }
        }
      }

      const element = {
        style: {},
        removeCalled: false,
        remove() {
          this.removeCalled = true
        }
      }
      createdElements.push(element)
      return element
    }
  }

  const window = {
    getComputedStyle(element) {
      if (element.style.color === 'var(--color-primary)') {
        return { color: 'rgb(20, 40, 60)' }
      }

      if (element.style.color === 'var(--surface-background-color)') {
        return { color: 'rgb(250, 250, 250)' }
      }

      if (element.style.color === 'transparent') {
        return { color: 'rgba(0, 0, 0, 0)' }
      }

      return { color: element.style.color }
    }
  }

  const ChartController = loadChartController({ document, window })
  const controller = new ChartController()
  controller.element = {
    appendedElements: [],
    appendChild(element) {
      this.appendedElements.push(element)
    }
  }

  return { controller, createdElements }
}

test('resolveGeoChartColorOptions converts primary color-mix values to opaque shade colors', () => {
  const { controller, createdElements } = buildController()
  const options = {
    colorAxis: {
      colors: [
        'color-mix(in oklab, var(--color-primary) 10%, transparent)',
        'color-mix(in oklab, var(--color-primary) 100%, transparent)'
      ]
    },
    datalessRegionColor: 'color-mix(in oklab, var(--color-primary) 10%, transparent)',
    defaultColor: 'color-mix(in oklab, var(--color-primary) 30%, transparent)',
    backgroundColor: {
      fill: 'transparent'
    }
  }

  const resolvedOptions = controller.resolveGeoChartColorOptions(options)

  assert.deepEqual(resolvedOptions.colorAxis.colors, [
    'rgb(227, 229, 231)',
    'rgb(20, 40, 60)'
  ])
  assert.equal(resolvedOptions.datalessRegionColor, 'rgb(227, 229, 231)')
  assert.equal(resolvedOptions.defaultColor, 'rgb(181, 187, 193)')
  assert.equal(resolvedOptions.backgroundColor.fill, 'rgba(0, 0, 0, 0)')
  assert.notEqual(resolvedOptions.colorAxis, options.colorAxis)
  assert.notEqual(resolvedOptions.backgroundColor, options.backgroundColor)
  assert.ok(createdElements.every((element) => element.removeCalled))
})

test('geoRows accepts country code region values', () => {
  const { controller } = buildController()
  controller.seriesValue = [{
    name: 'Active accounts',
    data: [
      { region: 'AU', value: 58 },
      { code: 'US', value: 225 },
      { country: 'MY', count: 44 },
      ['TH', 39]
    ]
  }]

  assert.equal(JSON.stringify(controller.geoRows()), JSON.stringify([
    ['AU', 58],
    ['US', 225],
    ['MY', 44],
    ['TH', 39]
  ]))
})

test('renderChart leaves axis options alone when integerTicksValue is false', () => {
  const { controller } = buildController()
  let captured = null
  class ApexCharts {
    constructor(_element, options) {
      captured = options
    }
    render() {}
  }

  controller.seriesValue = [{ name: 'Jobs', data: [0, 1, 2] }]
  controller.typeValue = 'line'
  controller.optionsValue = { yaxis: { labels: { style: { colors: 'red' } } } }
  controller.heightValue = 280
  controller.integerTicksValue = false
  controller.renderChart(ApexCharts)

  assert.equal(captured.yaxis.stepSize, undefined)
  assert.equal(captured.yaxis.decimalsInFloat, undefined)
  assert.equal(captured.yaxis.labels.formatter, undefined)
  assert.equal(captured.yaxis.labels.style.colors, 'red')
})

test('renderChart applies integer tick options when integerTicksValue is true', () => {
  const { controller } = buildController()
  let captured = null
  class ApexCharts {
    constructor(_element, options) {
      captured = options
    }
    render() {}
  }

  controller.seriesValue = [{ name: 'Jobs', data: [0, 1, 2] }]
  controller.typeValue = 'bar'
  controller.optionsValue = {
    yaxis: { labels: { style: { colors: 'red' } } },
    xaxis: { categories: ['Mon', 'Tue', 'Wed'] }
  }
  controller.heightValue = 280
  controller.integerTicksValue = true
  controller.renderChart(ApexCharts)

  assert.equal(captured.yaxis.stepSize, 1)
  assert.equal(captured.yaxis.decimalsInFloat, 0)
  assert.equal(captured.yaxis.labels.style.colors, 'red')
  assert.equal(captured.yaxis.labels.formatter(0.0), '0')
  assert.equal(captured.yaxis.labels.formatter(1.5), '2')
  assert.equal(captured.xaxis.stepSize, undefined)
  assert.equal(captured.xaxis.categories[0], 'Mon')
})

test('integer ticks wrap an existing yaxis formatter with rounded values', () => {
  const { controller } = buildController()
  const axis = controller.integerAxis({
    labels: {
      formatter(val) {
        return `n=${val}`
      }
    }
  })

  assert.equal(axis.labels.formatter(1.5), 'n=2')
  assert.equal(axis.stepSize, 1)
})

function captureChart(setup) {
  const { controller } = buildController()
  let captured = null
  class ApexCharts {
    constructor(_element, options) {
      captured = options
    }
    render() {}
  }

  controller.seriesValue = [{ name: 'Plays', data: [2400, 1200000] }]
  controller.typeValue = 'column'
  controller.heightValue = 280
  controller.integerTicksValue = false
  controller.compactTicksValue = false
  setup(controller)
  controller.renderChart(ApexCharts)
  return captured
}

test('renderChart leaves axis options alone when compactTicksValue is false', () => {
  const captured = captureChart((controller) => {
    controller.optionsValue = { yaxis: { labels: { style: { colors: 'red' } } } }
  })

  assert.equal(captured.yaxis.labels.formatter, undefined)
  assert.equal(captured.yaxis.labels.style.colors, 'red')
  assert.equal(captured.tooltip, undefined)
})

test('renderChart compacts value-axis ticks and leaves non-numeric labels alone', () => {
  const captured = captureChart((controller) => {
    controller.documentElementLang = 'en'
    controller.optionsValue = {
      xaxis: { categories: ['Mon', 'Tue'] },
      yaxis: { labels: { style: { colors: 'red' } } }
    }
    controller.compactTicksValue = true
  })

  assert.equal(captured.yaxis.labels.formatter(2400), '2.4K')
  assert.equal(captured.yaxis.labels.formatter(1200000), '1.2M')
  assert.equal(captured.yaxis.labels.formatter(1.6), '1.6')
  assert.equal(captured.yaxis.labels.formatter('Mon'), 'Mon')
  assert.equal(captured.yaxis.labels.formatter(null), null)
  assert.equal(captured.yaxis.labels.style.colors, 'red')
  assert.equal(captured.xaxis.labels, undefined)
  assert.equal(captured.xaxis.categories[0], 'Mon')
  assert.equal(captured.tooltip, undefined)
})

test('compact ticks chain an existing yaxis formatter', () => {
  const captured = captureChart((controller) => {
    controller.optionsValue = {
      yaxis: {
        labels: {
          formatter(value) {
            return `n=${value}`
          }
        }
      }
    }
    controller.compactTicksValue = true
  })

  assert.equal(captured.yaxis.labels.formatter(2400), 'n=2.4K')
})

test('compact ticks format each yaxis in an array', () => {
  const captured = captureChart((controller) => {
    controller.optionsValue = {
      yaxis: [
        {},
        {
          labels: {
            formatter(value) {
              return `b=${value}`
            }
          }
        }
      ]
    }
    controller.compactTicksValue = true
  })

  assert.equal(captured.yaxis[0].labels.formatter(2400), '2.4K')
  assert.equal(captured.yaxis[1].labels.formatter(1200000), 'b=1.2M')
  assert.equal(captured.yaxis[1].labels.formatter('Tue'), 'b=Tue')
})

test('horizontal bars compact the value axis and the tooltip formatter', () => {
  const captured = captureChart((controller) => {
    controller.typeValue = 'bar'
    controller.optionsValue = {
      plotOptions: { bar: { horizontal: true } },
      xaxis: { categories: ['API', 'Billing'] },
      yaxis: { labels: { style: { colors: 'red' } } }
    }
    controller.compactTicksValue = true
  })

  assert.equal(captured.xaxis.labels.formatter(2400), '2.4K')
  assert.equal(captured.xaxis.labels.formatter(1200000), '1.2M')
  assert.equal(captured.xaxis.labels.formatter('API'), 'API')
  assert.equal(captured.yaxis.labels.formatter(1200000), '1.2M')
  assert.equal(captured.yaxis.labels.formatter('Billing'), 'Billing')
  assert.equal(captured.yaxis.labels.style.colors, 'red')
  assert.equal(captured.tooltip, undefined)
})

test('integer ticks round before compact ticks shorten', () => {
  const captured = captureChart((controller) => {
    controller.optionsValue = {
      yaxis: {
        labels: {
          formatter(value) {
            return `n=${value}`
          }
        }
      },
      xaxis: { categories: ['Mon', 'Tue'] }
    }
    controller.integerTicksValue = true
    controller.compactTicksValue = true
  })

  assert.equal(captured.yaxis.labels.formatter(1.6), 'n=2')
  assert.equal(captured.yaxis.labels.formatter(2400.4), 'n=2.4K')
  assert.equal(captured.yaxis.labels.formatter(1200000.6), 'n=1.2M')
  assert.equal(captured.yaxis.stepSize, 1)
  assert.equal(captured.yaxis.decimalsInFloat, 0)
  assert.equal(captured.xaxis.stepSize, undefined)
  assert.equal(captured.xaxis.labels, undefined)
})

test('horizontal bars round before compact when both tick options are on', () => {
  const captured = captureChart((controller) => {
    controller.typeValue = 'bar'
    controller.optionsValue = {
      plotOptions: { bar: { horizontal: true } },
      xaxis: { categories: ['API', 'Billing'] }
    }
    controller.integerTicksValue = true
    controller.compactTicksValue = true
  })

  assert.equal(captured.xaxis.labels.formatter(1.6), '2')
  assert.equal(captured.xaxis.labels.formatter(2400.4), '2.4K')
  assert.equal(captured.yaxis.labels.formatter(1200000.6), '1.2M')
  assert.equal(captured.yaxis.labels.formatter('API'), 'API')
  assert.equal(captured.yaxis.stepSize, 1)
})

test('compact formatter uses the document language and is built once', () => {
  let constructed = 0
  const RealNumberFormat = Intl.NumberFormat
  function CountingNumberFormat(...args) {
    constructed += 1
    return new RealNumberFormat(...args)
  }

  const { controller } = buildController()
  const ChartController = loadChartController({
    Intl: { NumberFormat: CountingNumberFormat },
    document: { documentElement: { lang: 'de' } },
    window: {}
  })
  const german = new ChartController()
  german.element = controller.element
  german.seriesValue = [{ name: 'Plays', data: [2400] }]
  german.typeValue = 'line'
  german.optionsValue = { yaxis: {} }
  german.heightValue = 280
  german.integerTicksValue = false
  german.compactTicksValue = true
  let captured = null
  class ApexCharts {
    constructor(_element, options) {
      captured = options
    }
    render() {}
  }
  german.renderChart(ApexCharts)
  const formatted = captured.yaxis.labels.formatter(2400)
  captured.yaxis.labels.formatter(1200000)
  captured.yaxis.labels.formatter(800)

  assert.equal(formatted, new RealNumberFormat('de', {
    notation: 'compact',
    maximumFractionDigits: 1
  }).format(2400))
  assert.equal(constructed, 1)
})

test('geochart connect does not render an Apex chart when compact ticks are on', async () => {
  const { controller } = buildController()
  controller.typeValue = 'geochart'
  controller.compactTicksValue = true
  controller.optionsValue = { region: 'world' }
  let renderedApex = false
  let renderedGeo = false
  controller.loadGoogleCharts = async () => ({})
  controller.renderChart = () => {
    renderedApex = true
  }
  controller.renderGeoChart = () => {
    renderedGeo = true
  }

  await controller.connect()

  assert.equal(renderedApex, false)
  assert.equal(renderedGeo, true)
  assert.equal(controller.compactNumberFormat, undefined)
})

test('integer ticks skip a non-numeric xaxis and keep a numeric xaxis', () => {
  const { controller } = buildController()
  const categoryAxis = controller.integerAxis({ type: 'category' }, { numericOnly: true })
  const numericAxis = controller.integerAxis({ type: 'numeric' }, { numericOnly: true })

  assert.equal(categoryAxis.stepSize, undefined)
  assert.equal(numericAxis.stepSize, 1)
  assert.equal(numericAxis.labels.formatter('3.2'), '3')
})

function categoryNames(count) {
  return Array.from({ length: count }, (_, index) => `Day ${index}`)
}

test('renderChart leaves category labels alone when maxCategoryLabelsValue is off', () => {
  const captured = captureChart((controller) => {
    controller.optionsValue = {
      xaxis: { categories: categoryNames(10) },
      yaxis: { labels: { style: { colors: 'red' } } }
    }
    controller.maxCategoryLabelsValue = 0
  })

  assert.equal(captured.xaxis.labels, undefined)
  assert.equal(captured.tooltip, undefined)
  assert.equal(captured.yaxis.labels.style.colors, 'red')
})

test('visible category indexes keep the first and last of a 60 day axis', () => {
  const { controller } = buildController()
  const visible = [...controller.visibleCategoryIndexes(60, 8)].sort((a, b) => a - b)

  assert.deepEqual(visible, [0, 8, 17, 25, 34, 42, 51, 59])
})

test('renderChart thins category labels and keeps the tooltip title', () => {
  const categories = categoryNames(10)
  const captured = captureChart((controller) => {
    controller.optionsValue = {
      xaxis: {
        categories,
        labels: { style: { colors: 'red' } }
      },
      tooltip: { theme: 'light' }
    }
    controller.maxCategoryLabelsValue = 4
  })

  const format = captured.xaxis.labels.formatter
  assert.equal(format(categories[0], categories[0], { i: 0 }), 'Day 0')
  assert.equal(format(categories[3], categories[3], { i: 3 }), 'Day 3')
  assert.equal(format(categories[1], categories[1], { i: 1 }), '')
  assert.equal(format(categories[9], categories[9], { i: 9 }), 'Day 9')
  assert.equal(format('Day 6', 6), 'Day 6')
  assert.equal(captured.xaxis.labels.style.colors, 'red')
  assert.equal(captured.xaxis.categories.length, 10)
  assert.equal(captured.tooltip.theme, 'light')
  assert.equal(captured.tooltip.x.formatter('Day 1'), 'Day 1')
  assert.equal(captured.tooltip.x.formatter(categories[4]), 'Day 4')
})

test('category thinning shows every label when the count is within the max', () => {
  const captured = captureChart((controller) => {
    controller.optionsValue = {
      xaxis: { categories: ['Mon', 'Tue', 'Wed'] },
      tooltip: { theme: 'light' }
    }
    controller.maxCategoryLabelsValue = 5
  })

  assert.equal(captured.xaxis.labels, undefined)
  assert.equal(captured.tooltip.theme, 'light')
  assert.equal(captured.tooltip.x, undefined)
})

test('category thinning chains an existing xaxis formatter and blanks the rest', () => {
  const categories = categoryNames(10)
  const captured = captureChart((controller) => {
    controller.optionsValue = {
      xaxis: {
        categories,
        labels: {
          formatter(value) {
            return `n=${value}`
          }
        }
      }
    }
    controller.maxCategoryLabelsValue = 4
  })

  const format = captured.xaxis.labels.formatter
  assert.equal(format(categories[0], categories[0], { i: 0 }), 'n=Day 0')
  assert.equal(format(categories[1], categories[1], { i: 1 }), '')
  assert.equal(format(categories[9], categories[9], { i: 9 }), 'n=Day 9')
})

test('horizontal bars thin yaxis categories and keep the tooltip label', () => {
  const categories = categoryNames(10)
  const captured = captureChart((controller) => {
    controller.typeValue = 'bar'
    controller.optionsValue = {
      plotOptions: { bar: { horizontal: true } },
      xaxis: { categories },
      yaxis: { labels: { style: { colors: 'red' } } },
      tooltip: { theme: 'dark' }
    }
    controller.maxCategoryLabelsValue = 4
  })

  const format = captured.yaxis.labels.formatter
  assert.equal(format(categories[0], { dataPointIndex: 0 }), 'Day 0')
  assert.equal(format(categories[1], { dataPointIndex: 1 }), '')
  assert.equal(format(categories[9], { dataPointIndex: 9 }), 'Day 9')
  assert.equal(format(2400, { dataPointIndex: 1, seriesIndex: 0 }), '2400')
  assert.equal(captured.yaxis.labels.style.colors, 'red')
  assert.equal(captured.xaxis.labels, undefined)
  assert.equal(captured.tooltip.theme, 'dark')
  assert.equal(captured.tooltip.x.formatter(categories[1]), 'Day 1')
  assert.equal(captured.tooltip.y, undefined)
})

test('category thinning leaves a host tooltip x formatter in place', () => {
  const categories = categoryNames(10)
  const hostFormatter = (value) => `keep ${value}`
  const captured = captureChart((controller) => {
    controller.optionsValue = {
      xaxis: { categories },
      tooltip: { x: { formatter: hostFormatter }, theme: 'light' }
    }
    controller.maxCategoryLabelsValue = 4
  })

  assert.equal(captured.tooltip.x.formatter, hostFormatter)
  assert.equal(captured.tooltip.x.formatter('Day 1'), 'keep Day 1')
  assert.equal(captured.xaxis.labels.formatter(categories[1], categories[1], { i: 1 }), '')
})

test('category thinning leaves datetime and numeric x axes alone', () => {
  const datetimeChart = captureChart((controller) => {
    controller.optionsValue = {
      xaxis: { type: 'datetime', categories: categoryNames(10) }
    }
    controller.maxCategoryLabelsValue = 4
  })
  const numericChart = captureChart((controller) => {
    controller.optionsValue = {
      xaxis: { type: 'numeric', categories: categoryNames(10) }
    }
    controller.maxCategoryLabelsValue = 4
  })

  assert.equal(datetimeChart.xaxis.type, 'datetime')
  assert.equal(datetimeChart.xaxis.labels, undefined)
  assert.equal(datetimeChart.tooltip, undefined)
  assert.equal(numericChart.xaxis.type, 'numeric')
  assert.equal(numericChart.xaxis.labels, undefined)
  assert.equal(numericChart.tooltip, undefined)
})

test('geochart connect does not thin categories', async () => {
  const { controller } = buildController()
  controller.typeValue = 'geochart'
  controller.maxCategoryLabelsValue = 4
  controller.optionsValue = { region: 'world' }
  let renderedApex = false
  let renderedGeo = false
  controller.loadGoogleCharts = async () => ({})
  controller.renderChart = () => {
    renderedApex = true
  }
  controller.renderGeoChart = () => {
    renderedGeo = true
  }

  await controller.connect()

  assert.equal(renderedApex, false)
  assert.equal(renderedGeo, true)
})

test('normalizedCanvasColor returns rgb-compatible color strings', () => {
  const { controller } = buildController()

  assert.equal(controller.normalizedCanvasColor('oklch(0.3211 0 0)'), 'rgb(52, 52, 52)')
  assert.equal(controller.normalizedCanvasColor('transparent'), 'rgba(0, 0, 0, 0)')
})
