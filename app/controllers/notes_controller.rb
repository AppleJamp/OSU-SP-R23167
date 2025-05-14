class NotesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_note, only: %i[ show edit update destroy ]

  # GET /notes
  def index
    # Začneme s policy_scope a rovnou přidáme includes pro N+1
    # Načteme uživatele, kategorie a tagy spolu s poznámkami, abychom se vyhnuli N+1
    notes_query = policy_scope(Note).includes(:user, :categories, :tags, reminders: :note)
    # .with_attached_attachments # Pro ActiveStorage, pokud zobrazujeme info o přílohách
    # .with_rich_text_content # Pro ActionText, pokud je potřeba načíst obsah hromadně (méně časté pro index)

    # Filtrování podle priority
    if params[:priority_filter].present? && params[:priority_filter] != ""
      notes_query = notes_query.where(priority: params[:priority_filter])
    end

    # Filtrování podle kategorie
    if params[:category_id_filter].present? && params[:category_id_filter] != ""
      # Již používáme joins, což je v pořádku. Pokud bychom chtěli filtrovat a zároveň mít includes,
      # museli bychom zvážit `eager_load` nebo `preload` a `references`
      # Pro jednoduchost ponecháme stávající joins pro tento filtr.
      # Pokud bychom chtěli čistě `includes` a pak filtrovat v Ruby, nebylo by to efektivní.
      # V tomto případě kombinace `joins` pro filtrování a `includes` pro zobrazení je běžná.
      # Abychom zajistili, že `includes` stále funguje i po `joins`, můžeme je mít na začátku.
      notes_query = notes_query.joins(:categories).where(categories: { id: params[:category_id_filter] }).distinct
    end

    # Řazení
    sort_column = white_listed_sort_column(params[:sort_by])
    sort_direction = white_listed_sort_direction(params[:sort_direction])
    notes_query = notes_query.order(sort_column => sort_direction)

    # Ladící výpisy (můžeš je pak smazat)
    # Rails.logger.debug "Počet poznámek PŘED pagy: #{notes_query.count}"
    # Rails.logger.debug "Dotaz PŘED pagy: #{notes_query.to_sql}"

    @pagy, @notes = pagy(notes_query, items: 3, limit: 3) # Používáme items: 3 a limit: 3

    # Rails.logger.debug "Pagy objekt: #{@pagy.inspect}"
    # Rails.logger.debug "Pagy pages (počet stránek): #{@pagy.pages}"
    # Rails.logger.debug "Pagy count (celkový počet položek dle pagy): #{@pagy.count}"
    # Rails.logger.debug "Počet poznámek NA AKTUÁLNÍ STRÁNCE (@notes.size): #{@notes.size}"

    # Výpočet sumy priorit pro aktuálně zobrazené (vyfiltrované a stránkované) poznámky
    # Toto je spíše ukázka, praktičtější by mohla být suma pro všechny poznámky uživatele
    # @current_notes_priority_sum = @notes.sum(&:priority) # Toto by sečítalo v Ruby, ne v DB
    # Pro DB sumu na aktuální kolekci by to bylo složitější po paginaci.

    # Suma priorit všech poznámek aktuálního uživatele (bez ohledu na filtry a stránkování na indexu)
    if current_user
      @user_total_priority_sum = current_user.notes.sum(:priority)
    end


    authorize @notes
  end


  # PATCH/PUT /notes/1
  def update
    authorize @note
    if @note.update(note_params)
      redirect_to @note, notice: "Note was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /notes/1
  def destroy
    authorize @note
    @note.destroy
    redirect_to notes_url, notice: "Note was successfully destroyed.", status: :see_other
  end

  private
  def set_note
    @note = Note.find(params[:id])
  end

  def note_params
    params.require(:note).permit(
      :title,
      :priority,
      :content,
      attachments: [],
      category_ids: [], # Ponecháváme pro formulář pro vytváření/editaci poznámek
      tag_ids: [],      # Ponecháváme pro formulář pro vytváření/editaci poznámek
      reminders_attributes: [:id, :remind_at, :description, :_destroy]
    )
  end

  def white_listed_sort_column(column_name)
    %w[title priority created_at updated_at].include?(column_name) ? column_name : "created_at"
  end

  def white_listed_sort_direction(direction)
    %w[asc desc].include?(direction.to_s.downcase) ? direction.to_s.downcase : "desc"
  end
end