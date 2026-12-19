# frozen_string_literal: true

require "json"
require "benchmark"
require_relative "../config/environment"

module InlineEditBench
  module_function

  def median(samples)
    sorted = samples.sort
    sorted[sorted.size / 2]
  end

  def render_partial(partial, locals = {})
    ApplicationController.renderer.render(partial: partial, locals: locals)
  end

  def measure_partial(partial, locals = {})
    render_partial(partial, locals)
    html = nil
    samples = 7.times.map do
      started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      html = render_partial(partial, locals)
      (Process.clock_gettime(Process::CLOCK_MONOTONIC) - started) * 1000.0
    end
    {
      render_ms: median(samples).round(2),
      html_bytes: html.bytesize,
      toolbar_menus: html.scan("flat-pack-richtext-bubble-menu").size,
      toolbar_templates: html.scan("data-flat-pack-inline-edit-toolbar").size,
      status_marks: html.scan("fp-inline-edit__status").size
    }
  end

  def connect_metrics(url)
    require "selenium-webdriver"
    options = Selenium::WebDriver::Chrome::Options.new
    options.add_argument("--headless=new")
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
    options.add_argument("--window-size=1440,1200")
    driver = Selenium::WebDriver.for(:chrome, options: options)
    driver.navigate.to(url)
    wait = Selenium::WebDriver::Wait.new(timeout: 20)
    wait.until { driver.execute_script("return Boolean(window.Stimulus)") }
    wait.until do
      driver.execute_script(<<~JS)
        const element = document.querySelector("#plain-bench [data-controller~='flat-pack--inline-edit']")
        return Boolean(element && window.Stimulus?.getControllerForElementAndIdentifier(element, "flat-pack--inline-edit"))
      JS
    end

    script = <<~JS
      const section = arguments[0]
      const rounds = arguments[1]
      const done = arguments[arguments.length - 1]
      const application = window.Stimulus
      const allElements = [...document.querySelectorAll("[data-controller~='flat-pack--inline-edit']")]
      const allControllers = allElements.map((element) => application.getControllerForElementAndIdentifier(element, "flat-pack--inline-edit"))
      const root = document.querySelector(section)
      const elements = [...root.querySelectorAll("[data-controller~='flat-pack--inline-edit']")]
      const controllers = elements.map((element) => application.getControllerForElementAndIdentifier(element, "flat-pack--inline-edit"))

      const samples = []
      let observers = 0
      let styleReads = 0
      const OriginalObserver = window.MutationObserver
      const originalStyle = window.getComputedStyle.bind(window)

      const runRound = (index) => {
        if (index >= rounds) {
          window.MutationObserver = OriginalObserver
          window.getComputedStyle = originalStyle
          allControllers.forEach((controller) => controller.connect())
          const sorted = samples.slice().sort((a, b) => a - b)
          done({
            connect_ms: sorted[Math.floor(sorted.length / 2)],
            mutation_observers: observers,
            computed_style_reads: styleReads,
            fields: controllers.length
          })
          return
        }

        allControllers.forEach((controller) => controller.disconnect())
        observers = 0
        styleReads = 0
        window.MutationObserver = class extends OriginalObserver {
          constructor(callback) {
            observers += 1
            super(callback)
          }
        }
        window.getComputedStyle = function(node, pseudo) {
          styleReads += 1
          return originalStyle(node, pseudo)
        }

        const started = performance.now()
        controllers.forEach((controller) => controller.connect())
        requestAnimationFrame(() => {
          samples.push(performance.now() - started)
          window.MutationObserver = OriginalObserver
          window.getComputedStyle = originalStyle
          runRound(index + 1)
        })
      }

      runRound(0)
    JS

    plain = driver.execute_async_script(script, "#plain-bench", 7)
    rich = driver.execute_async_script(script, "#rich-bench", 7)
    driver.quit
    {plain: plain, rich: rich}
  rescue => error
    {error: error.message}
  end
end

result = {
  plain: InlineEditBench.measure_partial("demo/inline_edits/bench_plain"),
  rich: InlineEditBench.measure_partial("demo/inline_edits/bench_rich")
}

if ENV["BENCH_URL"].present?
  result[:connect] = InlineEditBench.connect_metrics(ENV["BENCH_URL"])
end

puts JSON.pretty_generate(result)
