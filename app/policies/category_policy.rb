# app/policies/category_policy.rb
class CategoryPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      scope.all # Všichni přihlášení uživatelé vidí všechny kategorie
    end
  end

  def index?
    user.present? # Jakýkoli přihlášený uživatel
  end

  def show?
    user.present? # Jakýkoli přihlášený uživatel
  end

  def create?
    user.admin? # Pouze admin
  end

  def new?
    create?
  end

  def update?
    user.admin? # Pouze admin
  end

  def edit?
    update?
  end

  def destroy?
    # Zde máme v modelu Category callback `before_destroy :check_for_notes`,
    # který zabrání smazání, pokud má kategorie poznámky.
    # Pundit policy tedy může povolit smazání adminovi, ale modelová logika to může stále blokovat.
    user.admin? # Pouze admin
  end
end