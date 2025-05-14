# app/mailers/note_mailer.rb
class NoteMailer < ApplicationMailer
  def notify_author_on_creation(note)
    @note = note
    @user = @note.user

    # Pokud @user nebo @user.email není k dispozici, e-mail se nepošle
    return unless @user && @user.email.present?

    mail(to: @user.email, subject: "Nová poznámka '#{@note.title}' byla vytvořena")
  end
end