# frozen_string_literal: true

COUNT = 10_000
BATCH = 500

first_names = Rails.root.join("db/first_names.txt").read.split("\n").map(&:strip).reject(&:empty?)
last_names = Rails.root.join("db/last_names.txt").read.split("\n").map(&:strip).reject(&:empty?)
raise "Need first_names.txt lines" if first_names.empty?
raise "Need last_names.txt lines" if last_names.empty?

job_titles = [
  "Software Engineer", "Senior Software Engineer", "Engineering Manager",
  "Product Manager", "HR Business Partner", "Recruiter", "Sales Representative",
  "Account Executive", "Finance Analyst", "Operations Lead", "Support Engineer"
].freeze

countries = %w[US CA GB DE IN AU SG JP BR].freeze
departments = Employee::DEPARTMENTS

now = Time.current.utc

Employee.delete_all

rows = COUNT.times.map do |i|
  fn = first_names[i % first_names.size]
  ln = last_names[(i / first_names.size) % last_names.size]
  country = countries[i % countries.size]
  {
    full_name: "#{fn} #{ln}",
    job_title: job_titles[i % job_titles.size],
    country: country,
    salary: BigDecimal(((45_000 + (i * 97) % 155_000) + (i % 100) * 50).to_s),
    email: "employee.#{i}@example.test",
    department: departments[i % departments.size],
    hire_date: Date.new(2015, 1, 1) + (i % 3000),
    created_at: now,
    updated_at: now
  }
end

rows.each_slice(BATCH) do |slice|
  Employee.insert_all(slice) # rubocop:disable Rails/SkipsModelValidations
end

puts "Seeded #{Employee.count} employees."
