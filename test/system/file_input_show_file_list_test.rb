# frozen_string_literal: true

require "test_helper"

class FileInputShowFileListTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "a dropzone with show_file_list false still dispatches the change event" do
    visit "/demo/forms/file_input"
    stem = Rails.root.join("tmp/mix-stem.txt")
    FileUtils.mkdir_p(stem.dirname)
    File.write(stem, "mix")

    page.execute_script(<<~JS)
      window.fileInputEvents = []
      document.addEventListener("flat-pack:file-input:change", (event) => {
        const files = event.detail && event.detail.files ? event.detail.files : []
        window.fileInputEvents.push({
          keys: Object.keys(event.detail || {}),
          names: Array.from(files).map((file) => file.name),
          files: Array.from(files).every((file) => file instanceof File)
        })
      })
    JS

    within("#file-input-host-list") do
      refute_selector "[data-flat-pack--file-input-target='fileList']", visible: :all
      attach_file("stems", stem.to_s, make_visible: true)
      refute_selector "[data-flat-pack--file-input-target='fileList']", visible: :all
      assert_text "mix-stem.txt"
    end

    payload = page.evaluate_script("window.fileInputEvents")
    assert_equal 1, payload.length
    assert_equal ["files"], payload.first["keys"]
    assert_equal ["mix-stem.txt"], payload.first["names"]
    assert_equal true, payload.first["files"]
  ensure
    FileUtils.rm_f(Rails.root.join("tmp/mix-stem.txt"))
  end

  test "a dropzone shows one row per file and a thumbnail for an image" do
    visit "/demo/forms/file_input"
    image = Rails.root.join("public/images/hero-packhelp.png")
    pdf = Rails.root.join("tmp/notes.pdf")
    FileUtils.mkdir_p(pdf.dirname)
    File.write(pdf, "%PDF-1.1\n1 0 obj<<>>endobj\ntrailer<<>>\n%%EOF\n")

    page.execute_script(<<~JS)
      window.fileInputEvents = []
      document.addEventListener("flat-pack:file-input:change", (event) => {
        const files = event.detail && event.detail.files ? event.detail.files : []
        window.fileInputEvents.push({
          keys: Object.keys(event.detail || {}),
          names: Array.from(files).map((file) => file.name)
        })
      })
    JS

    within("#file-input-with-list") do
      attach_file("mixed-files", [image.to_s, pdf.to_s], make_visible: true)

      assert_selector "[data-flat-pack--file-input-target='fileList'] > div", count: 2
      assert_selector "[data-flat-pack--file-input-target='fileList'] img", count: 1
      refute_selector "[data-flat-pack--file-input-target='preview']", visible: :all

      image_row = find("[data-flat-pack--file-input-target='fileList'] > div", text: "hero-packhelp.png")
      within(image_row) do
        thumbnail = find("img")
        assert_equal "", thumbnail["alt"]
        assert_match(/\Ablob:/, thumbnail["src"])
        assert_includes thumbnail["class"], "h-10"
        assert_includes thumbnail["class"], "w-10"
        assert_includes thumbnail["class"], "object-cover"
        assert_includes thumbnail["class"], "rounded-[var(--radius-md)]"
        assert_selector "button"
      end

      pdf_row = find("[data-flat-pack--file-input-target='fileList'] > div", text: "notes.pdf")
      within(pdf_row) do
        assert_no_selector "img"
        assert_selector "svg", count: 2
        assert_text "notes.pdf"
      end

      within(image_row) { find("button").click }
      assert_selector "[data-flat-pack--file-input-target='fileList'] > div", count: 1
      assert_no_selector "img"
      assert_text "notes.pdf"
    end

    payload = page.evaluate_script("window.fileInputEvents")
    assert_equal ["files"], payload.first["keys"]
    assert_equal ["hero-packhelp.png", "notes.pdf"], payload.first["names"]
    assert_equal ["files"], payload.last["keys"]
    assert_equal ["notes.pdf"], payload.last["names"]
  ensure
    FileUtils.rm_f(Rails.root.join("tmp/notes.pdf"))
  end

  test "a long filename truncates inside the dropzone and keeps the remove button" do
    visit "/demo/forms/file_input"
    long_name = "Screenshot_2018-10-03_clare_cousins_(_clarecousins)_•_Instagram_photos_and_videos_438_548.png"
    long_file = Rails.root.join("tmp", long_name)
    FileUtils.mkdir_p(long_file.dirname)
    File.write(long_file, "png")

    within("[data-file-input-host='progress']") do
      attach_file("documents", long_file.to_s, make_visible: true)
      assert_selector "[data-flat-pack--file-input-target='fileList'] > div", count: 1
      assert_selector "button"
    end

    metrics = page.evaluate_script(<<~JS)
      (() => {
        const dropzone = document.querySelector("[data-file-input-host='progress'] .flat-pack-file-input")
        const row = dropzone.querySelector("[data-flat-pack--file-input-target='fileList'] > div")
        const filename = Array.from(row.querySelectorAll("div")).find((node) => node.textContent === #{long_name.to_json})
        const remove = row.querySelector("button")
        const dropzoneBox = dropzone.getBoundingClientRect()
        const rowBox = row.getBoundingClientRect()
        const removeBox = remove.getBoundingClientRect()
        return {
          rowFitsDropzone: rowBox.right <= dropzoneBox.right + 1 && rowBox.left >= dropzoneBox.left - 1,
          filenameTruncated: filename.scrollWidth > filename.clientWidth + 1,
          removeVisible: removeBox.width >= 16 && removeBox.right <= dropzoneBox.right + 1
        }
      })()
    JS

    assert_equal true, metrics["rowFitsDropzone"]
    assert_equal true, metrics["filenameTruncated"]
    assert_equal true, metrics["removeVisible"]
  ensure
    FileUtils.rm_f(Rails.root.join("tmp", "Screenshot_2018-10-03_clare_cousins_(_clarecousins)_•_Instagram_photos_and_videos_438_548.png"))
  end

  test "preview false keeps the file icon for an image" do
    visit "/demo/forms/file_input"
    page.execute_script(<<~JS)
      const input = document.querySelector("#documents")
      const transfer = new DataTransfer()
      transfer.items.add(new File(["png"], "pic.png", { type: "image/png" }))
      input.files = transfer.files
      input.dispatchEvent(new Event("change", { bubbles: true }))
    JS

    within("[data-file-input-host='progress']") do
      assert_text "pic.png"
      assert_selector "[data-flat-pack--file-input-target='fileList'] > div", count: 1
      assert_no_selector "[data-flat-pack--file-input-target='fileList'] img"
      assert_selector "[data-flat-pack--file-input-target='fileList'] svg"
      refute_selector "[data-flat-pack--file-input-target='preview']", visible: :all
    end
  end
end
