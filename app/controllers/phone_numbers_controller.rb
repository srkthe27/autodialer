require 'csv'

class PhoneNumbersController < ApplicationController
  def index
    @phone_numbers = PhoneNumber.all
  end

  def upload
    numbers = []

    # From textarea
    if params[:numbers_text].present?
      numbers += params[:numbers_text].split("\n").map(&:strip)
    end

    # From CSV file
    if params[:csv_file].present?
      csv = CSV.read(params[:csv_file].path)
      csv.each { |row| numbers << row[0].to_s.strip }
    end

    numbers.each do |num|
      clean_num = num.gsub(/\D/, '') # keep digits only
      next unless clean_num.length == 10 # only valid Indian numbers

      PhoneNumber.find_or_create_by(number: clean_num) do |p|
        p.label = "Imported"
        p.status = "pending"
        p.consent = false
      end
    end

    redirect_to phone_numbers_path, notice: "#{numbers.count} numbers uploaded."
  end

  def consent
    @phone_number = PhoneNumber.find(params[:id])
    @phone_number.update(consent: true)
    redirect_to phone_numbers_path, notice: "Consent given for #{@phone_number.number}"
  end

  # ✅ Add this new action below
  def start_calls
    consented_numbers = PhoneNumber.where(consent: true)

    consented_numbers.each do |phone|
      begin
        call = TWILIO_CLIENT.calls.create(
          from: ENV['TWILIO_PHONE_NUMBER'],
          to: "+91#{phone.number}",
          url: "#{ENV['APP_HOST']}/twilio/call",
          status_callback: "#{ENV['APP_HOST']}/twilio/status",
          status_callback_event: ['completed', 'failed', 'busy', 'no-answer']
        )
        phone.update(status: "calling")
      rescue => e
        phone.update(status: "error: #{e.message}")
      end
    end

    redirect_to phone_numbers_path, notice: "Calling started for consented numbers."
  end
end
