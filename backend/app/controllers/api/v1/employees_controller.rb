# frozen_string_literal: true

module Api
  module V1
    class EmployeesController < ApplicationController
      before_action :set_employee, only: %i[show update destroy]

      def index
        employees = Employee.order(:id).limit(500)
        render json: employees.map { |e| employee_json(e) }
      end

      def show
        render json: employee_json(@employee)
      end

      def create
        employee = Employee.new(employee_params)
        if employee.save
          render json: employee_json(employee), status: :created
        else
          render json: { errors: employee.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @employee.update(employee_params)
          render json: employee_json(@employee)
        else
          render json: { errors: @employee.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @employee.destroy!
        head :no_content
      end

      private

      def set_employee
        @employee = Employee.find(params[:id])
      end

      def employee_params
        params.require(:employee).permit(
          :full_name, :job_title, :country, :salary, :email, :department, :hire_date
        )
      end

      def employee_json(employee)
        {
          id: employee.id,
          full_name: employee.full_name,
          job_title: employee.job_title,
          country: employee.country,
          salary: employee.salary.to_f,
          email: employee.email,
          department: employee.department,
          hire_date: employee.hire_date&.iso8601
        }
      end
    end
  end
end
