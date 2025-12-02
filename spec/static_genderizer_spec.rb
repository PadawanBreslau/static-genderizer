# frozen_string_literal: true

require "spec_helper"

RSpec.describe StaticGenderizer do
  before(:all) do
    # Configure the gem to use the bundled test data and load languages
    data_path = File.expand_path("data", __dir__)

    StaticGenderizer.configure do |c|
      c.data_path = data_path
      c.languages = [:en, :pl]
      c.case_sensitive = false
    end
  end

  it "loads languages" do
    expect(StaticGenderizer.loader.languages).to include(:en, :pl)
  end

  it "classifies tokens as first if present in CSV gender column and others as last" do
    # en.csv contains John (M), Mary (F), Smith (no gender -> last)
    result = StaticGenderizer.analyze("John Smith")
    expect(result.first_names).to eq(["John"])
    expect(result.last_names).to eq(["Smith"])
    expect(result.gender).to eq(:male)
    expect(result.language).to eq(:en)
  end

  it "respects explicit language when supported" do
    result = StaticGenderizer.analyze("Jan Kowalski", language: :pl)
    expect(result.language).to eq(:pl)
    expect(result.first_names).to eq(["Jan"])
    expect(result.last_names).to eq(["Kowalski"])
    expect(result.gender).to eq(:male)
  end

  it "searches across languages when language not provided" do
    # both en and pl loaded; "Anna Nowak" should match Anna (female) in pl
    result = StaticGenderizer.analyze("Anna Nowak")
    expect(result.first_names).to include("Anna")
    expect(result.gender).to eq(:female)
  end

  it "returns unknown gender if no first name matches" do
    result = StaticGenderizer.analyze("X Æ A-12")
    expect(result.first_names).to be_empty
    expect(result.gender).to eq(:unknown)
  end

  it "supports multiple first/last tokens" do
    # Anna Maria Kowalska where Maria not present -> Maria treated as last (per rule),
    # but Anna is a first name.
    result = StaticGenderizer.analyze("Anna Maria Kowalska", language: :pl)
    expect(result.first_names).to eq(["Anna"])
    expect(result.last_names).to include("Maria", "Kowalska")
    expect(result.gender).to eq(:female)
  end
end
