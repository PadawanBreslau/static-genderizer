# frozen_string_literal: true

require "set"
require "csv"

module StaticGenderizer
  # Loads per-language CSVs into in-memory lookup tables.
  #
  # Expected CSV format: headers name,gender
  # - if gender is present and equals 'M' or 'F' (case-insensitive) -> treat as first name entry
  # - if gender empty -> treat as last name entry
  #
  class Loader
    attr_reader :config, :languages, :first_names, :last_names

    def initialize(config)
      @config = config
      @languages = []
      # first_names[lang] => { normalized_name => [genders...] }
      @first_names = Hash.new { |h, k| h[k] = {} }
      # last_names[lang] => Set of normalized last names
      @last_names = Hash.new { |h, k| h[k] = Set.new }
    end

    # Load all configured languages (config.languages). Normalizes languages to symbols.
    def load_all_languages
      @languages = Array(config.languages).map { |l| l.to_s.downcase.to_sym }
      @languages.each do |lang|
        load_language(lang)
      end
    end

    # Loads a specific language (by symbol or string)
    def load_language(lang)
      lang = lang.to_s.downcase.to_sym
      return unless config.languages.map { |l| l.to_s.downcase.to_sym }.include?(lang)

      base = File.join(config.data_path, lang.to_s)
      csv_file = base + ".csv"

      if File.exist?(csv_file)
        load_names_csv(lang, csv_file)
      else
        warn "StaticGenderizer: CSV not found for language #{lang} at #{csv_file}"
      end
    end

    private

    def normalize_token(token)
      t = token.to_s.strip
      t = t.downcase unless config.case_sensitive
      t
    end

    def load_names_csv(lang, path)
      CSV.foreach(path, headers: true).with_index(1) do |row, idx|
        name = row['name'].to_s.strip
        next if name.empty?
        gender_raw = row['gender'].to_s.strip

        token = normalize_token(name)
        if gender_raw.to_s.strip.empty?
          last_names[lang] << token
        else
          g = gender_raw[0].upcase
          g = (g == "M" ? "M" : (g == "F" ? "F" : "U"))
          (first_names[lang][token] ||= []) << g
        end
      end
    rescue CSV::MalformedCSVError => e
      warn "StaticGenderizer: malformed CSV #{path}: #{e.message}"
    end
  end
end
