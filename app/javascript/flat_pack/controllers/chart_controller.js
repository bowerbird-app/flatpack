// FlatPack Chart Stimulus Controller
import { Controller } from "@hotwired/stimulus"

const GOOGLE_CHARTS_LOADER_URL = "https://www.gstatic.com/charts/loader.js"
let googleChartsPromise = null

export default class extends Controller {
  static values = {
    series: Array,
    type: { type: String, default: "line" },
    options: { type: Object, default: {} },
    height: { type: Number, default: 280 },
    integerTicks: { type: Boolean, default: false },
    compactTicks: { type: Boolean, default: false },
    maxCategoryLabels: { type: Number, default: 0 }
  }

  async connect() {
    try {
      if (this.isGeoChart()) {
        const google = await this.loadGoogleCharts()
        this.renderGeoChart(google)
        return
      }

      if (this.compactTicksValue) this.ensureCompactNumberFormat()

      const ApexCharts = await this.loadApexCharts()
      this.renderChart(ApexCharts)
    } catch (error) {
      console.error("Failed to load chart:", error)
      this.showError()
    }
  }

  disconnect() {
    // Destroy chart instance to prevent memory leaks
    if (this.chart) {
      if (typeof this.chart.destroy === "function") {
        this.chart.destroy()
      } else if (typeof this.chart.clearChart === "function") {
        this.chart.clearChart()
      }
      this.chart = null
    }
  }

  isGeoChart() {
    return this.typeValue === "geochart"
  }

  async loadApexCharts() {
    // Import ApexCharts from CDN via import maps
    const module = await import("apexcharts")
    return module.default || module
  }

  async loadGoogleCharts() {
    if (!googleChartsPromise) {
      googleChartsPromise = new Promise((resolve, reject) => {
        const loadGeoChart = () => {
          window.google.charts.load("current", { packages: ["geochart"] })
          window.google.charts.setOnLoadCallback(() => resolve(window.google))
        }

        if (window.google?.charts) {
          loadGeoChart()
          return
        }

        const script = document.createElement("script")
        script.src = GOOGLE_CHARTS_LOADER_URL
        script.async = true
        script.onload = loadGeoChart
        script.onerror = () => reject(new Error("Failed to load Google Charts"))
        document.head.appendChild(script)
      })
    }

    return googleChartsPromise
  }

  renderChart(ApexCharts) {
    const chartOptions = this.optionsValue.chart || {}
    let options = {
      ...this.optionsValue,
      series: this.seriesValue,
      chart: {
        ...chartOptions,
        type: this.typeValue,
        height: this.heightValue
      }
    }

    // Compact first, then integer. Integer wraps the compact formatter and
    // passes the rounded number in, so both options round and then shorten.
    if (this.compactTicksValue) {
      this.ensureCompactNumberFormat()
      options = this.withCompactTicks(options)
    }

    if (this.integerTicksValue) {
      options = this.withIntegerTicks(options)
    }

    // Last, so a blank category label does not fall through integer or compact
    // formatters. Number("") is 0, which would draw a tick for a hidden date.
    options = this.withMaxCategoryLabels(options)

    // Create and render chart
    this.chart = new ApexCharts(this.element, options)
    this.chart.render()
  }

  withIntegerTicks(options) {
    return {
      ...options,
      yaxis: this.integerAxis(options.yaxis),
      xaxis: this.integerAxis(options.xaxis, { numericOnly: true })
    }
  }

  withCompactTicks(options) {
    const format = (value) => this.toCompactTick(value)
    const yaxis = this.withLabelFormatter(options.yaxis, format)

    if (!this.horizontalValueAxis(options)) {
      return { ...options, yaxis }
    }

    // Horizontal bars draw value ticks with the x-axis formatter. Tooltip
    // values still use the y-axis formatter, so both axes get the same wrap.
    // Category labels are not numbers and pass through.
    return {
      ...options,
      xaxis: this.withLabelFormatter(options.xaxis, format),
      yaxis
    }
  }

  horizontalValueAxis(options) {
    return options?.plotOptions?.bar?.horizontal === true
  }

  withMaxCategoryLabels(options) {
    const maxLabels = this.maxCategoryLabelsValue
    if (!Number.isInteger(maxLabels) || maxLabels < 1) return options
    if (this.isGeoChart()) return options

    const categories = this.categoryNames(options)
    if (!categories || categories.length <= maxLabels) return options

    const visible = this.visibleCategoryIndexes(categories.length, maxLabels)
    const horizontal = this.horizontalValueAxis(options)
    const axisKey = horizontal ? "yaxis" : "xaxis"
    const transform = (value, ...rest) => this.thinnedCategoryLabel(value, rest, categories, visible)

    return {
      ...options,
      [axisKey]: this.withLabelFormatter(options[axisKey], transform, { emptyStopsChain: true }),
      tooltip: this.withRawCategoryTooltip(options.tooltip)
    }
  }

  categoryNames(options) {
    const xaxis = options?.xaxis
    if (!xaxis || typeof xaxis !== "object" || Array.isArray(xaxis)) return null
    if (xaxis.type === "datetime" || xaxis.type === "numeric") return null

    const categories = xaxis.categories
    if (!Array.isArray(categories) || categories.length === 0) return null
    return categories
  }

  // Evenly spaced slots from the category count. The first and last indexes
  // are always included. Rounding can land two slots on one index, so the
  // chart keeps about maxLabels labels, not a guaranteed exact count.
  visibleCategoryIndexes(count, maxLabels) {
    const visible = new Set()
    const slots = Math.max(maxLabels, 2)
    const lastSlot = slots - 1

    for (let slot = 0; slot < slots; slot += 1) {
      visible.add(Math.round((slot * (count - 1)) / lastSlot))
    }

    visible.add(0)
    visible.add(count - 1)
    return visible
  }

  categoryLabelIndex(value, rest, categories) {
    for (const arg of rest) {
      if (!arg || typeof arg !== "object") continue
      if (Number.isInteger(arg.dataPointIndex) && arg.dataPointIndex >= 0) return arg.dataPointIndex
      if (Number.isInteger(arg.i) && arg.i >= 0) return arg.i
    }

    for (const arg of rest) {
      if (Number.isInteger(arg) && arg >= 0 && arg < categories.length) return arg
    }

    const found = categories.indexOf(value)
    return found === -1 ? null : found
  }

  thinnedCategoryLabel(value, rest, categories, visible) {
    if (typeof value === "number") return value

    const index = this.categoryLabelIndex(value, rest, categories)
    if (index == null || visible.has(index)) return value
    if (categories[index] !== value && String(categories[index]) !== String(value)) return value
    return ""
  }

  // ApexCharts paints the tooltip title with the category axis formatter
  // (yaxis on a horizontal bar, xaxis otherwise), then replaces it when
  // tooltip.x.formatter is set. tooltip.y.formatter is the value, so it stays
  // alone. A host formatter already on tooltip.x is left as they wrote it.
  withRawCategoryTooltip(tooltip) {
    const current = tooltip && typeof tooltip === "object" && !Array.isArray(tooltip) ? tooltip : {}
    const x = current.x && typeof current.x === "object" && !Array.isArray(current.x) ? current.x : {}
    if (typeof x.formatter === "function") return tooltip || current

    return {
      ...current,
      x: {
        ...x,
        formatter: (value) => value
      }
    }
  }

  integerAxis(axis, { numericOnly = false } = {}) {
    if (Array.isArray(axis)) {
      return axis.map((item) => this.integerAxis(item, { numericOnly }))
    }

    const current = axis && typeof axis === "object" ? axis : {}
    if (numericOnly && current.type && current.type !== "numeric") {
      return current
    }
    if (numericOnly && Array.isArray(current.categories) && current.categories.length > 0) {
      return current
    }

    const next = {
      ...this.withLabelFormatter(current, (value) => this.toIntegerTick(value)),
      decimalsInFloat: current.decimalsInFloat ?? 0
    }

    if (current.stepSize == null) {
      next.stepSize = 1
    }

    return next
  }

  withLabelFormatter(axis, transform, { emptyStopsChain = false } = {}) {
    if (Array.isArray(axis)) {
      return axis.map((item) => this.withLabelFormatter(item, transform, { emptyStopsChain }))
    }

    const current = axis && typeof axis === "object" ? axis : {}
    const labels = { ...(current.labels || {}) }
    const existingFormatter = labels.formatter
    labels.formatter = (value, ...rest) => {
      const nextValue = transform(value, ...rest)
      if (emptyStopsChain && nextValue === "") return ""
      if (typeof existingFormatter === "function") {
        return emptyStopsChain
          ? existingFormatter(nextValue, ...rest)
          : existingFormatter(nextValue, rest[0])
      }
      if (typeof nextValue === "string") return nextValue
      if (typeof nextValue === "number" && Number.isFinite(nextValue)) return String(nextValue)
      return nextValue
    }

    return { ...current, labels }
  }

  toIntegerTick(value) {
    const number = this.finiteNumber(value)
    if (number === null) return value
    return Math.round(number)
  }

  toCompactTick(value) {
    const prepared = this.integerTicksValue ? this.toIntegerTick(value) : value
    const number = this.finiteNumber(prepared)
    if (number === null) return value
    return this.ensureCompactNumberFormat().format(number)
  }

  finiteNumber(value) {
    const number = typeof value === "string" ? Number(value) : value
    if (typeof number !== "number" || !Number.isFinite(number)) return null
    return number
  }

  ensureCompactNumberFormat() {
    if (this.compactNumberFormat) return this.compactNumberFormat

    const language = document.documentElement?.lang
    this.compactNumberFormat = new Intl.NumberFormat(language || undefined, {
      notation: "compact",
      maximumFractionDigits: 1
    })
    return this.compactNumberFormat
  }

  renderGeoChart(google) {
    const { regionLabel = "Region", valueLabel = this.geoSeriesName(), ...chartOptions } = this.optionsValue
    const resolvedChartOptions = this.resolveGeoChartColorOptions(chartOptions)
    const data = google.visualization.arrayToDataTable([
      [regionLabel, valueLabel],
      ...this.geoRows()
    ])

    this.element.style.height = `${this.heightValue}px`
    this.element.style.width = "100%"
    this.chart = new google.visualization.GeoChart(this.element)
    this.chart.draw(data, resolvedChartOptions)
  }

  resolveGeoChartColorOptions(options) {
    const resolvedOptions = { ...options }

    if (resolvedOptions.colorAxis?.colors) {
      resolvedOptions.colorAxis = {
        ...resolvedOptions.colorAxis,
        colors: resolvedOptions.colorAxis.colors.map((color) => this.resolveGeoChartColor(color))
      }
    }

    const colorOptionKeys = ["datalessRegionColor", "defaultColor"]
    colorOptionKeys.forEach((key) => {
      if (resolvedOptions[key]) {
        resolvedOptions[key] = this.resolveGeoChartColor(resolvedOptions[key])
      }
    })

    if (resolvedOptions.backgroundColor?.fill) {
      resolvedOptions.backgroundColor = {
        ...resolvedOptions.backgroundColor,
        fill: this.resolveGeoChartColor(resolvedOptions.backgroundColor.fill)
      }
    }

    return resolvedOptions
  }

  resolveGeoChartColor(color) {
    if (typeof color !== "string") return color

    const primaryOpacityMatch = color.match(/^color-mix\(in oklab, var\(--color-primary\) (\d+)%, transparent\)$/)
    if (primaryOpacityMatch) {
      return this.primaryColorShade(Number(primaryOpacityMatch[1]) / 100)
    }

    return this.computedColor(color)
  }

  primaryColorShade(opacity) {
    const primaryColor = this.computedColor("var(--color-primary)")
    const primaryChannels = this.colorChannels(primaryColor)
    if (!primaryChannels) return primaryColor

    const backgroundColor = this.computedColor("var(--surface-background-color)")
    const backgroundChannels = this.colorChannels(backgroundColor) || { red: 255, green: 255, blue: 255 }

    return this.rgbColor({
      red: this.blendColorChannel(primaryChannels.red, backgroundChannels.red, opacity),
      green: this.blendColorChannel(primaryChannels.green, backgroundChannels.green, opacity),
      blue: this.blendColorChannel(primaryChannels.blue, backgroundChannels.blue, opacity)
    })
  }

  colorChannels(color) {
    const rgbChannels = color.match(/^rgba?\((\d+),\s*(\d+),\s*(\d+)(?:,\s*[\d.]+)?\)$/)
    if (rgbChannels) {
      return {
        red: Number(rgbChannels[1]),
        green: Number(rgbChannels[2]),
        blue: Number(rgbChannels[3])
      }
    }

    const hexChannels = color.match(/^#([\da-f]{3}|[\da-f]{6})$/i)
    if (!hexChannels) return null

    const hex = hexChannels[1].length === 3
      ? hexChannels[1].split("").map((channel) => `${channel}${channel}`).join("")
      : hexChannels[1]

    return {
      red: parseInt(hex.slice(0, 2), 16),
      green: parseInt(hex.slice(2, 4), 16),
      blue: parseInt(hex.slice(4, 6), 16)
    }
  }

  blendColorChannel(foreground, background, opacity) {
    return Math.round((foreground * opacity) + (background * (1 - opacity)))
  }

  rgbColor({ red, green, blue }) {
    return `rgb(${red}, ${green}, ${blue})`
  }

  computedColor(color) {
    const colorProbe = document.createElement("span")
    colorProbe.style.color = color
    colorProbe.style.display = "none"
    this.element.appendChild(colorProbe)

    const computedColor = window.getComputedStyle(colorProbe).color || color
    colorProbe.remove()

    return this.normalizedCanvasColor(computedColor)
  }

  normalizedCanvasColor(color) {
    const context = document.createElement("canvas").getContext("2d")
    if (!context) return color

    if (typeof context.fillRect !== "function" || typeof context.getImageData !== "function") {
      context.fillStyle = color
      return context.fillStyle || color
    }

    context.clearRect(0, 0, 1, 1)
    context.fillStyle = color
    context.fillRect(0, 0, 1, 1)

    const { data } = context.getImageData(0, 0, 1, 1)
    const [red, green, blue, alpha] = data
    if (alpha === 255) {
      return `rgb(${red}, ${green}, ${blue})`
    }

    const normalizedAlpha = Number((alpha / 255).toFixed(3))
    return `rgba(${red}, ${green}, ${blue}, ${normalizedAlpha})`
  }

  geoSeriesName() {
    if (Array.isArray(this.seriesValue) && this.seriesValue[0]?.name) {
      return this.seriesValue[0].name
    }

    return "Value"
  }

  geoRows() {
    return this.geoDataPoints().map((point) => {
      if (Array.isArray(point)) {
        return [String(point[0]), Number(point[1])]
      }

      const region = point.region || point.code || point.name || point.country
      const value = point.value ?? point.val ?? point.count ?? point.data
      return [String(region), Number(value)]
    }).filter(([region, value]) => region && Number.isFinite(value))
  }

  geoDataPoints() {
    if (Array.isArray(this.seriesValue) && Array.isArray(this.seriesValue[0]?.data)) {
      return this.seriesValue[0].data
    }

    return Array.isArray(this.seriesValue) ? this.seriesValue : []
  }

  showError() {
    this.element.innerHTML = `
      <div class="flex items-center justify-center p-8 text-center">
        <div style="color: var(--surface-muted-content-color)">
          <svg class="w-12 h-12 mx-auto mb-4" fill="none" viewBox="0 0 24 24" stroke="currentColor">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
          </svg>
          <p class="text-sm">Failed to load chart</p>
          <p class="text-xs mt-1">Please check your internet connection</p>
        </div>
      </div>
    `
  }

  // Update chart data dynamically (optional enhancement)
  updateSeries(newSeries) {
    if (this.chart) {
      this.chart.updateSeries(newSeries)
    }
  }

  // Update chart options dynamically (optional enhancement)
  updateOptions(newOptions) {
    if (this.chart) {
      this.chart.updateOptions(newOptions)
    }
  }
}
