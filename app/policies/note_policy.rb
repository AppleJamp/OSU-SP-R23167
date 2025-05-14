# app/policies/note_policy.rb
class NotePolicy < ApplicationPolicy
  # Metoda pro scope - určuje, které záznamy uživatel uvidí v seznamu (např. index)
  class Scope < Scope
    def resolve
      if user.admin?
        scope.all # Admin vidí všechny poznámky
      else
        scope.where(user_id: user.id) # Běžný uživatel vidí jen své poznámky
      end
    end
  end

  # Může uživatel vidět seznam poznámek (index)?
  def index?
    user.present? # Jakýkoli přihlášený uživatel může vidět seznam (svých) poznámek
  end

  # Může uživatel vidět konkrétní poznámku (show)?
  def show?
    return true if user.admin? # Admin může vidět jakoukoli poznámku
    record.user_id == user.id # Běžný uživatel může vidět jen svou poznámku
  end

  # Může uživatel vytvářet nové poznámky (create/new)?
  def create?
    user.present? # Jakýkoli přihlášený uživatel může vytvářet poznámky
  end

  def new?
    create?
  end

  # Může uživatel upravovat poznámku (update/edit)?
  def update?
    return true if user.admin? && record.user.present? # Admin může upravovat jakoukoli poznámku (pokud má vlastníka)
    return true if user.admin? && record.user.nil? # Admin může upravit i poznámku bez vlastníka (pokud by existovala)
    record.user_id == user.id # Běžný uživatel může upravovat jen svou poznámku
  end

  def edit?
    update?
  end

  # Může uživatel mazat poznámku (destroy)?
  def destroy?
    return true if user.admin? && record.user.present?
    return true if user.admin? && record.user.nil?
    record.user_id == user.id # Běžný uživatel může mazat jen svou poznámku
  end
end