# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::SalaryInsights", type: :request do
  before do
    Employee.delete_all
    Employee.create!(
      full_name: "A", job_title: "Engineer", country: "DE", salary: 70_000,
      email: "a@t.test", department: "Engineering", hire_date: Date.current
    )
  end

  it "returns insights for a country" do
    get "/api/v1/salary_insights", params: { country: "DE" }
    expect(response).to have_http_status(:ok)
    body = JSON.parse(response.body)
    expect(body["employee_count"]).to eq(1)
    expect(body["avg_salary"]).to eq(70_000.0)
  end
end
