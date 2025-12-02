# frozen_string_literal: true

module StaticGenderizer
  # Simple result object returned by analyze
  class Result
    attr_reader :first_names, :last_names, :language, :gender

    # first_names, last_names: arrays of original tokens (preserve original casing)
    # language: symbol or nil (language that best matched)
    # gender: :male, :female, :unknown
    def initialize(first_names:, last_names:, language:, gender:)
      @first_names = Array(first_names)
      @last_names = Array(last_names)
      @language = language
      @gender = gender
    end

    def to_h
      {
        first_names: first_names,
        last_names: last_names,
        language: language,
        gender: gender
      }
    end
  end
end