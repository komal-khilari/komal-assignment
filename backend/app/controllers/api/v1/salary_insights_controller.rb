# frozen_string_literal: true

module Api
  module V1
    class SalaryInsightsController < ApplicationController
      def show
        result = SalaryInsights.for_country(params.require(:country))
        render json: serialize(result)
      end

      private

      def serialize(result)
        {
          country: result.country,
          employee_count: result.employee_count,
          min_salary: result.min_salary,
          max_salary: result.max_salary,
          avg_salary: result.avg_salary,
          median_salary: result.median_salary,
          avg_salary_by_job_title: result.by_job_title.transform_values { |v| v[:avg] },
          detail_by_job_title: result.by_job_title
        }
      end
    end
  end
end
