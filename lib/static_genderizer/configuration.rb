# frozen_string_literal: true

module StaticGenderizer
  # Holds configuration for the gem.
  class Configuration
    attr_accessor :data_path, :languages, :case_sensitive

    def initialize
      # folder where CSVs will be looked up (must be set by user typically)
      @data_path = File.join(Dir.pwd, "data")
      # languages to load as array of symbols/strings; default empty (no default language)
      @languages = []
      # token matching case-sensitivity
      @case_sensitive = false
    end
  end
end