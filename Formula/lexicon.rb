class Lexicon < Formula
  desc "CLI that analyzes a repo's package manager configs to identify used libraries and builds a shared, indexed cache of vendor documentation for coding agents"
  homepage "https://syntax.sh/lexicon"
  version "0.4.0"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/syntax-sh/lexicon-releases/releases/download/v0.4.0/lexicon-aarch64-apple-darwin.tar.gz"
      sha256 "38116bf209072506dbf1c255f5d6a20b00b1215d923f085ca96bdeaee8a0d8df"
      mirror "https://github.com/syntax-sh/lexicon/releases/download/v0.4.0/lexicon-aarch64-apple-darwin.tar.gz"
      sha256 "38116bf209072506dbf1c255f5d6a20b00b1215d923f085ca96bdeaee8a0d8df"
    end
    if Hardware::CPU.intel?
      url "https://github.com/syntax-sh/lexicon-releases/releases/download/v0.4.0/lexicon-x86_64-apple-darwin.tar.gz"
      sha256 "245a4c6046e04c5ed4ad37ed08ecff70007f42069a7af8ac47526d071b612d56"
      mirror "https://github.com/syntax-sh/lexicon/releases/download/v0.4.0/lexicon-x86_64-apple-darwin.tar.gz"
      sha256 "245a4c6046e04c5ed4ad37ed08ecff70007f42069a7af8ac47526d071b612d56"
    end
  end
  if OS.linux? && Hardware::CPU.intel?
    url "https://github.com/syntax-sh/lexicon-releases/releases/download/v0.4.0/lexicon-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "fb48b7a466a5433e364361628d8b1981b9c9957d03f3073b01ddd0014a46b668"
    mirror "https://github.com/syntax-sh/lexicon/releases/download/v0.4.0/lexicon-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "fb48b7a466a5433e364361628d8b1981b9c9957d03f3073b01ddd0014a46b668"
  end

  BINARY_ALIASES = {
    "aarch64-apple-darwin":     {},
    "x86_64-apple-darwin":      {},
    "x86_64-pc-windows-gnu":    {},
    "x86_64-unknown-linux-gnu": {},
  }.freeze

  def target_triple
    cpu = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    os = OS.mac? ? "apple-darwin" : "unknown-linux-gnu"

    "#{cpu}-#{os}"
  end

  def install_binary_aliases!
    BINARY_ALIASES[target_triple.to_sym].each do |source, dests|
      dests.each do |dest|
        bin.install_symlink bin/source.to_s => dest
      end
    end
  end

  def install
    bin.install "lexicon" if OS.mac? && Hardware::CPU.arm?
    bin.install "lexicon" if OS.mac? && Hardware::CPU.intel?
    bin.install "lexicon" if OS.linux? && Hardware::CPU.intel?

    install_binary_aliases!

    # Homebrew will automatically install these, so we don't need to do that
    doc_files = Dir["README.*", "readme.*", "LICENSE", "LICENSE.*", "CHANGELOG.*"]
    leftover_contents = Dir["*"] - doc_files

    # Install any leftover files in pkgshare; these are probably config or
    # sample files.
    pkgshare.install(*leftover_contents) unless leftover_contents.empty?
  end
end
