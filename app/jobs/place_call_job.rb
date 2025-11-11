class PlaceCallJob < ApplicationJob
  queue_as :default

  def perform(phone_number_id, message: nil, audio_url: nil)
    pn = PhoneNumber.find(phone_number_id)
    return unless pn.consent

    call = TWILIO_CLIENT.calls.create(
      from: ENV['TWILIO_FROM_NUMBER'],
      to: pn.number,
      url: "#{ENV['APP_HOST']}/twilio/call?message=#{CGI.escape(message.to_s)}&audio_url=#{CGI.escape(audio_url.to_s)}",
      status_callback: "#{ENV['APP_HOST']}/twilio/status",
      status_callback_event: ['completed','failed','busy','no-answer']
    )
    CallLog.create(phone_number: pn, sid: call.sid, status: 'initiated')
    pn.update(status: 'calling')
  rescue Twilio::REST::RestError => e
    CallLog.create(phone_number: pn, status: 'failed', message: e.message)
    pn.update(status: 'failed')
  end
end
