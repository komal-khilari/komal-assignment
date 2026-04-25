# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Employees", type: :request do
  let(:headers) { { "CONTENT_TYPE" => "application/json" } }

  before do
    Employee.delete_all
  end

  it "creates and returns an employee" do
    post "/api/v1/employees",
         params: {
           employee: {
             full_name: "Sam Lee",
             job_title: "Engineer",
             country: "CA",
             salary: 120_000,
             email: "sam@example.test",
             department: "Engineering",
             hire_date: "2022-06-01"
           }
         }.to_json,
         headers: headers

    expect(response).to have_http_status(:created)
    body = JSON.parse(response.body)
    expect(body["email"]).to eq("sam@example.test")
    expect(body["salary"]).to eq(120_000.0)
  end

  it "lists employees" do
    Employee.create!(
      full_name: "X", job_title: "Y", country: "US", salary: 50_000,
      email: "x@t.test", department: "Sales", hire_date: Date.current
    )
    get "/api/v1/employees"
    expect(response).to have_http_status(:ok)
    expect(JSON.parse(response.body).size).to eq(1)
  end
end
