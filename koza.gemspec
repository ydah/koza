# frozen_string_literal: true

require_relative "lib/koza/version"

Gem::Specification.new do |spec|
  spec.name = "koza"
  spec.version = Koza::VERSION
  spec.authors = ["Yudai Takada"]

  spec.summary = "Rakugo-style programming language transpiler"
  spec.description = "Transpiles Rakugo-flavored .seki scripts into standalone Ruby."
  spec.required_ruby_version = ">= 3.1"

  spec.files = Dir.chdir(__dir__) do
    Dir["README.md", "Gemfile", "koza.gemspec", "lib/**/*.rb", "exe/*", "examples/**/*.seki"]
  end
  spec.bindir = "exe"
  spec.executables = ["koza"]
  spec.require_paths = ["lib"]

  spec.metadata = {
    "rubygems_mfa_required" => "true"
  }
end
