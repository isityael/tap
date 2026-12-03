#!/usr/bin/env bash
# Recalculate pinned hashes after Renovate bumps a formula or cask.
set -euo pipefail

ruby - "$@" <<'RUBY'
require "digest"
require "tmpdir"

verify_only = ARGV.first == "--check"
ARGV.shift if verify_only
abort "Usage: update-checksums.sh [--check] <formula-or-cask.rb>..." if ARGV.empty?

def refresh_checksum(stanza, version, download)
  url = stanza[/^\s*url "([^"]+)"$/, 1]
  checksum = /^([ \t]*sha256 ")[a-f0-9]{64}("$)/
  abort "Missing literal URL or pinned SHA-256" unless url && stanza.match?(checksum)

  url = url.gsub('#{version}', version.to_s)
  abort "Unsupported URL interpolation: #{url}" if url.include?('#{')
  abort "Download failed: #{url}" unless system("curl", "--fail", "--silent", "--show-error",
                                                "--location", "--proto", "=https", "--proto-redir", "=https",
                                                "--retry", "2", "--connect-timeout", "15", "--max-time", "180",
                                                "--output", download, url)

  sha256 = Digest::SHA256.file(download).hexdigest
  puts "#{url} -> #{sha256}"
  stanza.sub(checksum) { "#{$1}#{sha256}#{$2}" }
end

all_match = true
Dir.mktmpdir do |directory|
  download = File.join(directory, "asset")
  ARGV.each do |file|
    abort "Package definition does not exist: #{file}" unless File.file?(file)

    contents = File.read(file)
    if contents.match?(/^\s*sha256 :no_check$/)
      puts "Skipping #{file}: upstream serves a rolling download"
      next
    end

    version = contents[/^\s*version "([^"]+)"$/, 1]
    architecture = /^  on_(arm|intel) do\n.*?^  end$/m
    if contents.match?(architecture)
      updated = contents.gsub(architecture) { |block| refresh_checksum(block, version, download) }
    else
      updated = refresh_checksum(contents, version, download)
    end
    next if updated == contents

    if verify_only
      warn "Checksum mismatch: #{file}"
      all_match = false
    else
      File.write(file, updated)
    end
  end
end
exit 1 unless all_match
RUBY
