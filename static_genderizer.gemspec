# frozen_string_literal: true

lib = File.expand_path('../lib', __FILE__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require 'static_genderizer'

Gem::Specification.new do |spec|
  spec.name          = "static_genderizer"
  spec.version       = StaticGenderizer::VERSION rescue "0.0.0"
  spec.authors       = ["You"]
  spec.email         = ["you@example.com"]

  spec.summary       = "Name gender detection using static CSV files per-language"
  spec.description   = "Detect probable gender and split first/last name tokens using static CSV datasets."
  spec.homepage      = ""
  spec.license       = "MIT"

  spec.required_ruby_version = ">= 2.7"

  spec.files = Dir["lib/**/*.rb"] + Dir["spec/data/**/*"] + ["README.md", "LICENSE"]
  spec.require_paths = ["lib"]

  spec.add_development_dependency "rake"
  spec.add_development_dependency "rspec"
  spec.add_development_dependency "pry", "~> 0.14"
end
