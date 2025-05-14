# app/controllers/categories_controller.rb
class CategoriesController < ApplicationController
  before_action :authenticate_user! # Vyžaduje přihlášení pro všechny akce
  before_action :set_category, only: %i[ show edit update destroy ]

  # GET /categories
  def index
    categories_query = policy_scope(Category).order(:name) # Seřadíme kategorie podle jména
    authorize Category # Autorizujeme na třídu modelu pro index (nebo na @categories po pagy)

    @pagy, @categories = pagy(categories_query, items: 5, limit: 5) # Přidáno Pagy, 10 kategorií na stránku
  end

  # GET /categories/1
  def show
    authorize @category
  end

  # GET /categories/new
  def new
    @category = Category.new
    authorize @category
  end

  # GET /categories/1/edit
  def edit
    authorize @category
  end

  # POST /categories
  def create
    @category = Category.new(category_params)
    authorize @category # Autorizace před uložením

    if @category.save
      redirect_to category_url(@category), notice: "Category was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /categories/1
  def update
    authorize @category # Autorizace před aktualizací
    if @category.update(category_params)
      redirect_to category_url(@category), notice: "Category was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /categories/1
  def destroy
    authorize @category # Autorizace před smazáním
    if @category.destroy
      redirect_to categories_url, notice: "Category was successfully destroyed."
    else
      # Pokud before_destroy callback v modelu zabránil smazání, zobrazíme chybu
      redirect_to categories_url, alert: @category.errors.full_messages.join(', ')
    end
  end

  private
  def set_category
    @category = Category.find(params[:id])
  end

  def category_params
    params.require(:category).permit(:name) # Scaffold by měl toto vygenerovat správně
  end
end