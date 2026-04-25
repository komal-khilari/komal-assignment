# frozen_string_literal: true

require "rails_helper"

RSpec.describe SalaryInsights do
  before do
    Employee.delete_all
    Employee.create!(
      full_name: "A A", job_title: "Engineer", country: "US", salary: 80_000,
      email: "a@t.test", department: "Engineering", hire_date: Date.current
    )
    Employee.create!(
      full_name: "B B", job_title: "Engineer", country: "US", salary: 100_000,
      email: "b@t.test", department: "Engineering", hire_date: Date.current
    )
    Employee.create!(
      full_name: "C C", job_title: "Recruiter", country: "US", salary: 90_000,
      email: "c@t.test", department: "HR", hire_date: Date.current
    )
  end

  it "returns aggregates for a country" do
    r = described_class.for_country("US")
    expect(r.employee_count).to eq(3)
    expect(r.min_salary).to eq(80_000.0)
    expect(r.max_salary).to eq(100_000.0)
    expect(r.avg_salary).to be_within(0.01).of(270_000.0 / 3)
    expect(r.median_salary).to eq(90_000.0)
  end

  it "returns per job title stats" do
    r = described_class.for_country("US")
    eng = r.by_job_title["Engineer"]
    expect(eng[:count]).to eq(2)
    expect(eng[:avg]).to be_within(0.01).of(90_000.0)
  end

  it "returns empty metrics for unknown country" do
    r = described_class.for_country("ZZ")
    expect(r.employee_count).to eq(0)
    expect(r.avg_salary).to eq(0.0)
  end

  it "returns empty metrics for blank country" do
    r = described_class.for_country("  ")
    expect(r.employee_count).to eq(0)
  end
end
