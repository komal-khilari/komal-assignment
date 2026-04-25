# frozen_string_literal: true

class Employee < ApplicationRecord
  DEPARTMENTS = %w[Engineering Sales Operations HR Finance Legal Product Support].freeze

  validates :full_name, :job_title, :country, :email, presence: true
  validates :email, uniqueness: { case_sensitive: false }
  validates :salary, numericality: { greater_than: 0 }
  validates :department, inclusion: { in: DEPARTMENTS }, allow_blank: true

  normalizes :email, with: ->(e) { e.strip.downcase }
  normalizes :country, with: ->(c) { c.strip }
  normalizes :full_name, with: ->(n) { n.strip }
  normalizes :job_title, with: ->(t) { t.strip }
end
