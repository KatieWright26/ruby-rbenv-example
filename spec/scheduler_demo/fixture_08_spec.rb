# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Scheduler demo fixtures" do
  # This repo has no application code. These are synthetic examples for
  # exercising Buildkite test reporting, not application regression tests.
  (56...64).each do |index|
    case_id = format("%02d", index + 1)
    word = "fixture-#{case_id}"
    quotient = index - 32
    remainder = index % 7

    it "preserves case #{case_id} when reversing a string twice" do
      expect(word.reverse.reverse).to eq(word)
    end

    it "preserves case #{case_id} when rotating an array and rotating back" do
      values = [word, "second", "third", "fourth", "fifth"]
      expect(values.rotate(index + 1).rotate(-index - 1)).to eq(values)
    end

    it "preserves case #{case_id} when splitting and joining fields" do
      fields = [word, "", "end", ""]
      expect(fields.join("|").split("|", -1)).to eq(fields)
    end

    it "recovers decimal case #{case_id} from its hexadecimal representation" do
      expect(Integer(quotient.to_s(16), 16)).to eq(quotient)
    end

    it "deduplicates case #{case_id} without changing first-seen order" do
      expect([word, "other", word, "last", "other"].uniq).to eq([word, "other", "last"])
    end

    it "returns the right quotient and remainder for case #{case_id}" do
      expect((quotient * 7 + remainder).divmod(7)).to eq([quotient, remainder])
    end

    it "returns the original values for case #{case_id} after a non-mutating hash merge" do
      original = { fixture: word, size: index }
      expect(original.merge(size: index + 1)).to eq(fixture: word, size: index + 1)
      expect(original).to eq(fixture: word, size: index)
    end
  end

  (35...40).each do |index|
    case_id = format("%02d", index + 1)

    it "intentionally flakes 10% of the time (case #{case_id})", :intentional_flake do
      # Optional replay for these fixtures; default to fresh randomness so
      # rerunning a failed example can pass without changing configuration.
      seed = ENV["DEMO_FLAKE_SEED"]
      roll = seed ? Random.new(Integer(seed, 10) + index).rand(10) : rand(10)
      expect(roll).not_to eq(0)
    end
  end
end
