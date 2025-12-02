  # frozen_string_literal: true

require "set"

module StaticGenderizer
  # Analyze a name string and decide first/last tokens and gender.
  #
  # Rules implemented:
  # - Tokenize input into tokens
  # - For the requested search set of languages:
  #     * If a token exists in a language's first_names table => treat token as first name for that language
  #     * Otherwise => treat token as last name for that language
  # - To produce a single language in the result: pick the language with the most token matches
  # - Gender is decided from the detected first-name tokens across the chosen language: majority rule from recorded genders (M/F), otherwise :unknown
  #
  class Genderizer
    attr_reader :loader

    def initialize(loader)
      @loader = loader
    end

    # name_string: String
    # language: optional symbol/string. If provided and is among loaded languages -> analyze only that language.
    #           otherwise analyze across all loaded languages.
    def analyze(name_string, language: nil)
      tokens = tokenize(name_string)
      return Result.new(first_names: [], last_names: [], language: nil, gender: :unknown) if tokens.empty?

      # Determine languages to search
      loaded = loader.languages
      requested = language ? language.to_s.downcase.to_sym : nil
      search_langs =
        if requested && loaded.include?(requested)
          [requested]
        else
          loaded
        end

      # For each language compute classification and matches count
      lang_results = {}
      search_langs.each do |lang|
        firsts = []
        lasts = []
        matches = 0

        tokens.each do |tok|
          nt = normalize_token(tok)
          if loader.first_names[lang].key?(nt)
            firsts << tok
            matches += 1
          else
            # everything that isn't a known first name becomes a last name
            lasts << tok
            # count last-name matches if token exists in last_names (helps scoring)
            matches += 1 if loader.last_names[lang].include?(nt)
          end
        end

        lang_results[lang] = { firsts: firsts, lasts: lasts, matches: matches }
      end

      # Choose best language by matches (highest). If tie, prefer the requested language if present.
      best_lang, best_data = nil, nil
      lang_results.each do |lang, data|
        if best_lang.nil? || data[:matches] > best_data[:matches] ||
           (data[:matches] == best_data[:matches] && language && lang == requested)
          best_lang = lang
          best_data = data
        end
      end

      # If no language had any matches (all matches 0), we still pick first searched language (if any)
      if best_lang.nil? && !search_langs.empty?
        best_lang = search_langs.first
        best_data = lang_results[best_lang]
      end

      # Decide gender from first_names in chosen language
      genders = []
      best_data[:firsts].each do |fn|
        nt = normalize_token(fn)
        recorded = loader.first_names[best_lang][nt]
        genders.concat(Array(recorded)) if recorded
      end
      gender = decide_gender_from_list(genders)

      Result.new(first_names: best_data[:firsts], last_names: best_data[:lasts], language: best_lang, gender: gender)
    end

    private

    def tokenize(name_string)
      return [] if name_string.nil?
      # Split on whitespace and commas/semicolons. Keep apostrophes in tokens.
      name_string.strip.split(/[\s,;]+/).map(&:strip).reject(&:empty?)
    end

    def normalize_token(token)
      t = token.to_s.strip
      t = t.downcase unless loader.config.case_sensitive
      t
    end

    def decide_gender_from_list(genders)
      return :unknown if genders.empty?

      counts = Hash.new(0)
      genders.each do |g|
        g_u = g.to_s.upcase
        counts[g_u] += 1
      end

      m = counts["M"]
      f = counts["F"]
      if m > f
        :male
      elsif f > m
        :female
      else
        :unknown
      end
    end
  end
end
