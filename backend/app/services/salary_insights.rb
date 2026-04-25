# frozen_string_literal: true

# Aggregates salary metrics for the HR dashboard.
class SalaryInsights
  Result = Data.define(
    :country,
    :employee_count,
    :min_salary,
    :max_salary,
    :avg_salary,
    :median_salary,
    :by_job_title
  )

  def self.for_country(country)
    new(country).call
  end

  def initialize(country)
    @country = country.to_s.strip
  end

  def call
    return empty_result if @country.blank?

    scope = Employee.where(country: @country)
    count = scope.count
    return empty_result if count.zero?

    stats = scope.pick(
      Arel.sql("MIN(salary)"),
      Arel.sql("MAX(salary)"),
      Arel.sql("AVG(salary)")
    )

    by_job_title = scope.group(:job_title).pluck(
      :job_title,
      Arel.sql("COUNT(*)"),
      Arel.sql("MIN(salary)"),
      Arel.sql("MAX(salary)"),
      Arel.sql("AVG(salary)")
    ).to_h do |title, cnt, mn, mx, av|
      [title, { count: cnt, min: mn.to_f, max: mx.to_f, avg: av.to_f }]
    end

    Result.new(
      country: @country,
      employee_count: count,
      min_salary: stats[0].to_f,
      max_salary: stats[1].to_f,
      avg_salary: stats[2].to_f,
      median_salary: median_for(scope),
      by_job_title: by_job_title
    )
  end

  private

  def median_for(scope)
    salaries = scope.order(:salary).pluck(:salary)
    n = salaries.size
    return 0.0 if n.zero?

    mid = n / 2
    if n.odd?
      salaries[mid].to_f
    else
      ((salaries[mid - 1] + salaries[mid]) / 2.0).to_f
    end
  end

  def empty_result
    Result.new(
      country: @country,
      employee_count: 0,
      min_salary: 0.0,
      max_salary: 0.0,
      avg_salary: 0.0,
      median_salary: 0.0,
      by_job_title: {}
    )
  end
end
