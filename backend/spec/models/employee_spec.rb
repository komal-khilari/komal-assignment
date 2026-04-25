# frozen_string_literal: true

require "rails_helper"

RSpec.describe Employee, type: :model do
  subject(:employee) do
    described_class.new(
      full_name: "Alex Morgan",
      job_title: "HR Business Partner",
      country: "US",
      salary: 95_000,
      email: "alex@example.test",
      department: "HR",
      hire_date: Date.current
    )
  end

  it "is valid with required attributes" do
    expect(employee).to be_valid
  end

  it "requires full_name" do
    employee.full_name = ""
    expect(employee).not_to be_valid
  end

  it "requires positive salary" do
    employee.salary = 0
    expect(employee).not_to be_valid
  end

  it "requires unique email" do
    employee.save!
    dup = described_class.new(employee.attributes.except("id"))
    dup.email = employee.email.upcase
    expect(dup).not_to be_valid
  end

  it "optionally validates department" do
    employee.department = "NotADepartment"
    expect(employee).not_to be_valid
  end
end
