class Dogcat < Formula
  include Language::Python::Virtualenv

  desc "File-based issue tracking for AI agents and humans"
  homepage "https://github.com/oroddlokken/dogcat"
  # Written by dogcat's scripts/update-homebrew at every release. Edit
  # scripts/homebrew-formula.rb.in in the dogcat repository instead.
  url "https://github.com/oroddlokken/dogcat/releases/download/v0.15.1/dogcat-homebrew-0.15.1.tar.gz"
  sha256 "734595f6c3171885adfb618b68ebaa3bc4a39273135448f2dc111784e6697cbe"
  license "MIT"

  depends_on "python@3.14"

  conflicts_with "dogcatwindowbed", because: "both install `dcat` and `dogcat`"

  # orjson's macOS wheel has no header room for the longer library ID that
  # Homebrew writes, and the install fails on it. This keeps the @rpath ID.
  preserve_rpath

  def install
    virtualenv_create(libexec, "python3.14", system_site_packages: false)
    pip = ["python3.14", "-m", "pip", "--python=#{libexec}/bin/python", "install", "--no-deps", "--no-cache-dir"]
    system(*pip, "--only-binary=:all:", "--require-hashes", "-r", "requirements.txt")
    system(*pip, *Dir["dogcat-*.whl"])
    bin.install_symlink libexec/"bin/dcat", libexec/"bin/dogcat"
    generate_completions_from_executable(bin/"dcat", shell_parameter_format: :typer)
  end

  test do
    system bin/"dcat", "init"
    system bin/"dcat", "create", "Homebrew test issue"
    assert_match "Homebrew test issue", shell_output("#{bin}/dcat list")
    system libexec/"bin/python", "-c", "import dogcat.stream, dogcat.tui.dashboard"
  end
end
