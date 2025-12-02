# frozen_string_literal: true

require "csv"
require "set"
require 'pry'

require_relative "static_genderizer/version"
require_relative "static_genderizer/configuration"
require_relative "static_genderizer/loader"
require_relative "static_genderizer/genderizer"
require_relative "static_genderizer/result"

module StaticGenderizer
  class << self
    # Configure and load CSVs
    def configure
      yield configuration if block_given?
      loader.load_all_languages
    end

    def configuration
      @configuration ||= Configuration.new
    end

    def loader
      @loader ||= Loader.new(configuration)
    end

    def genderizer
      @genderizer ||= Genderizer.new(loader)
    end

    # analyze(name_string, language: nil)
    # - if language is provided and loaded -> analyze only in that language
    # - otherwise analyze across all loaded languages
    def analyze(name_string, language: nil)
      genderizer.analyze(name_string, language: language)
    end
  end
end
