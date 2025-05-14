# Semestrální projekt - Poznámková aplikace v Ruby on Rails

Webová aplikace vytvořená v Ruby on Rails pro správu osobních poznámek, jejich kategorizaci, štítkování a nastavování připomínek. Umožňuje registraci a přihlašování uživatelů, správu práv a další funkce dle zadání semestrálního projektu.

## Splnění požadavků zadání

Přehled splnění jednotlivých bodů zadání semestrálního projektu:

1.  **Projekt bude obsahovat alespoň 5 databázových tabulek a k nim definovaných modelů (spojovací tabulky nejsou počítány) [5 bodů]**
    * **Řešeno:** Byly vytvořeny modely `User`, `Note`, `Category`, `Tag` a `Reminder`.
    * Místo v kódu:
        * [`app/models/user.rb`](./app/models/user.rb)
        * [`app/models/note.rb`](./app/models/note.rb)
        * [`app/models/category.rb`](./app/models/category.rb)
        * [`app/models/tag.rb`](./app/models/tag.rb)
        * [`app/models/reminder.rb`](./app/models/reminder.rb)
        * Odpovídající migrace pro vytvoření tabulek v `db/migrate/`.

2.  **Mezi modely budou definované asociace s dependencemi [2 body]**
    * **Řešeno:** Modely jsou logicky provázány pomocí standardních Rails asociací (`has_many`, `belongs_to`, `has_many :through`) a obsahují `dependent: :destroy` pro správu závislostí.
        * **a. has_one:** **Neřešeno** (Explicitně nepoužito.)
        * **b. belongs_to:** Řešeno:
            * [`app/models/note.rb`](./app/models/note.rb) (asociace `belongs_to :user`)
            * [`app/models/reminder.rb`](./app/models/reminder.rb) (asociace `belongs_to :note`)
            * [`app/models/note_category.rb`](./app/models/note_category.rb) (asociace `belongs_to :note`, `belongs_to :category`)
            * [`app/models/note_tag.rb`](./app/models/note_tag.rb) (asociace `belongs_to :note`, `belongs_to :tag`)
        * **c. has_many:** Řešeno:
            * [`app/models/user.rb`](./app/models/user.rb) (asociace `has_many :notes`)
            * [`app/models/note.rb`](./app/models/note.rb) (asociace `has_many :reminders`)
            * [`app/models/note.rb`](./app/models/note.rb) (asociace `has_many :note_categories`)
        * **d. has_many a has_many through:** Řešeno pro vazbu M:N mezi `Note` a `Category` a mezi `Note` a `Tag`.
            * [`app/models/note.rb`](./app/models/note.rb) (asociace `has_many :categories, through: :note_categories`)
            * [`app/models/category.rb`](./app/models/category.rb) (asociace `has_many :notes, through: :note_categories`)
            * [`app/models/note.rb`](./app/models/note.rb) (asociace `has_many :tags, through: :note_tags`)
            * [`app/models/tag.rb`](./app/models/tag.rb) (asociace `has_many :notes, through: :note_tags`)

3.  **Využití validací [3 body]**
    * **Řešeno:** V modelech jsou použity různé typy validací.
        * **a. presence:** [`app/models/user.rb`](./app/models/user.rb) (pro `name`), [`app/models/note.rb`](./app/models/note.rb) (pro `title`)
        * **b. uniqueness:** [`app/models/user.rb`](./app/models/user.rb) (pro `email`), [`app/models/category.rb`](./app/models/category.rb) (pro `name`)
        * **c. comparison:** [`app/models/reminder.rb`](./app/models/reminder.rb) (metoda `remind_at_cannot_be_in_the_past`)
        * **d. acceptance:** [`app/models/user.rb`](./app/models/user.rb) (pro `terms_accepted`)
        * **e. format:** [`app/models/user.rb`](./app/models/user.rb) (pro `email` s `URI::MailTo::EMAIL_REGEXP`)
        * **f. length:** [`app/models/note.rb`](./app/models/note.rb) (pro `title`), [`app/models/category.rb`](./app/models/category.rb) (pro `name`)
        * **g. numericality:** [`app/models/note.rb`](./app/models/note.rb) (pro `priority`)

4.  **Definování vlastní chybové hlášky u některé z validací [1 bod]**
    * **Řešeno:** V modelu `User` u validace `presence` pro atribut `name`.
    * Místo v kódu: [`app/models/user.rb`](./app/models/user.rb) (u `validates :name, presence: { message: "..." }`)

5.  **Využití alespoň 2 vlastních metod pro validaci [2 body]**
    * **Řešeno:**
        1.  [`app/models/reminder.rb`](./app/models/reminder.rb) (definice a volání `remind_at_cannot_be_in_the_past`)
        2.  [`app/models/note.rb`](./app/models/note.rb) (definice a volání `title_does_not_contain_forbidden_words`)

6.  **Použití minimálně 3 callbacků dle vlastního uvážení [3 body]**
    * **Řešeno:**
        1.  [`app/models/user.rb`](./app/models/user.rb) (`before_save :downcase_email`)
        2.  [`app/models/note.rb`](./app/models/note.rb) (`after_create :log_note_creation`)
        3.  [`app/models/category.rb`](./app/models/category.rb) (`before_destroy :check_for_notes`)

7.  **Využití ActionText (rich_text) ve view a modelu [1 bod]**
    * **Řešeno:** Atribut `content` v modelu `Note` používá `has_rich_text`. Ve formuláři pro poznámky je použito `form.rich_text_area :content`.
    * Místo v kódu:
        * [`app/models/note.rb`](./app/models/note.rb) (deklarace `has_rich_text :content`)
        * [`app/views/notes/_form.html.erb`](./app/views/notes/_form.html.erb) (použití `form.rich_text_area :content`)

8.  **Možnost nahrávat soubory pomocí Active Storage [1 bod]**
    * **Řešeno:** Model `Note` používá `has_many_attached :attachments`. Ve formuláři pro poznámky je pole pro nahrání více souborů.
    * Místo v kódu:
        * [`app/models/note.rb`](./app/models/note.rb) (deklarace `has_many_attached :attachments`)
        * [`app/views/notes/_form.html.erb`](./app/views/notes/_form.html.erb) (použití `form.file_field :attachments, multiple: true`)
        * [`app/controllers/notes_controller.rb`](./app/controllers/notes_controller.rb) (v `note_params` povoleno `attachments: []`)

9.  **Využití nested attributes v některém z formulářů [3 body]**
    * **Řešeno:** Model `Note` přijímá `nested_attributes_for :reminders`. Ve formuláři pro poznámky jsou pole pro připomínky.
    * Místo v kódu:
        * [`app/models/note.rb`](./app/models/note.rb) (deklarace `accepts_nested_attributes_for :reminders`)
        * [`app/views/notes/_form.html.erb`](./app/views/notes/_form.html.erb) (sekce s `form.fields_for :reminders`)
        * [`app/controllers/notes_controller.rb`](./app/controllers/notes_controller.rb) (v `note_params` povoleno `reminders_attributes: [...]`)

10. **Do aplikace se půjde přihlašovat a odhlašovat [2 body]**
    * **Řešeno:** Použit gem `Devise`.
    * Místo v kódu:
        * [`Gemfile`](./Gemfile) (přidán `gem 'devise'`)
        * [`config/routes.rb:4`](./config/routes.rb) (`devise_for :users`)
        * [`app/models/user.rb`](./app/models/user.rb) (konfigurace Devise modulů)
        * [`app/controllers/application_controller.rb`](./app/controllers/application_controller.rb) (konfigurace `permitted_parameters` pro Devise)
        * [`app/views/layouts/application.html.erb`](./app/views/layouts/application.html.erb) (odkazy pro přihlášení/odhlášení)

11. **V aplikaci budou definovány práva pro všechny akce [5 bodů]**
    * **Řešeno:** Použit gem `Pundit`.
        * **a. V aplikaci budou alespoň 2 různé role:** [`app/models/user.rb`](./app/models/user.rb) (definice `enum :role, { user: 0, admin: 1 }`).
        * **b. Akce v aplikaci budou autorizovány pomocí práv:** [`app/controllers/notes_controller.rb`](./app/controllers/notes_controller.rb) (použití `authorize` a `policy_scope`), [`app/controllers/categories_controller.rb`](./app/controllers/categories_controller.rb) (použití `authorize` a `policy_scope`), [`app/controllers/application_controller.rb`](./app/controllers/application_controller.rb) (`include Pundit::Authorization`).
        * **c. V aplikaci budou definovány alespoň 2 práva na CRUD operace:**
            * [`app/policies/note_policy.rb`](./app/policies/note_policy.rb) (např. definice metod `show?`, `create?`)
            * [`app/policies/category_policy.rb`](./app/policies/category_policy.rb) (např. definice metod `show?`, `create?`)

12. **Aplikace bude posílat alespoň 1 e-maily dle vlastního uvážení [2 body]**
    * **Řešeno:** Odeslání e-mailu autorovi po vytvoření poznámky.
    * Místo v kódu:
        * [`app/mailers/note_mailer.rb:3`](./app/mailers/note_mailer.rb) (metoda `notify_author_on_creation`)
        * [`app/views/note_mailer/notify_author_on_creation.html.erb`](./app/views/note_mailer/notify_author_on_creation.html.erb)
        * [`app/views/note_mailer/notify_author_on_creation.text.erb`](./app/views/note_mailer/notify_author_on_creation.text.erb)
        * [`app/models/note.rb`](./app/models/note.rb) (callback `after_create :send_creation_notification`)

13. **Data do tabulek půjdou plnit z UI aplikace [1 bod]**
    * **Řešeno:** Pro `Note` a `Category` přes scaffold generované formuláře. Pro `User` přes Devise registrační formulář.
    * Místo v kódu:
        * [`app/controllers/notes_controller.rb`](./app/controllers/notes_controller.rb) a [`app/views/notes/`](./app/views/notes/)
        * [`app/controllers/categories_controller.rb`](./app/controllers/categories_controller.rb) a [`app/views/categories/`](./app/views/categories/)
        * [`app/views/devise/registrations/new.html.erb`](./app/views/devise/registrations/new.html.erb) (upravený formulář)
        * [`config/routes.rb:2`](./config/routes.rb) (`resources :categories`)
        * [`config/routes.rb:3`](./config/routes.rb) (`resources :notes`)

14. **Využití překladů v aplikaci [2 body]**
    * **Řešeno:** Základní konfigurace I18n, české lokalizace pro Rails, Devise a vlastní modely/atributy. Použití `t()` helperu ve views.
        * **a. Ve view:** [`app/views/notes/index.html.erb`](./app/views/notes/index.html.erb) (např. `<h1><%= t('.title') %></h1>`)
        * **b. V chybové hlášce:** [`config/locales/cs.yml`](./config/locales/cs.yml) (překlady `activerecord.errors.messages` a `activerecord.attributes`). Vlastní chybová hláška v [`app/models/user.rb`](./app/models/user.rb) pro `name`.
    * Místo v kódu:
        * [`config/application.rb:25`](./config/application.rb) (nastavení I18n)
        * [`config/locales/cs.yml`](./config/locales/cs.yml)
        * Stažené soubory `rails.cs.yml` a `devise.cs.yml` v `config/locales/` (předpoklad)

15. **Filtry v UI aplikace [5 bodů]**
    * **Řešeno:** Na stránce `Notes#index`.
        * **a. Filtrování dle atributů u tabulky:** [`app/controllers/notes_controller.rb`](./app/controllers/notes_controller.rb) (logika pro `params[:priority_filter]`), [`app/views/notes/index.html.erb`](./app/views/notes/index.html.erb) (select box pro prioritu).
        * **b. Filtrování dle navázané asociace:** [`app/controllers/notes_controller.rb`](./app/controllers/notes_controller.rb) (logika pro `params[:category_id_filter]` s `joins`), [`app/views/notes/index.html.erb`](./app/views/notes/index.html.erb) (select box pro kategorii).
        * **c. Využití sort:** [`app/controllers/notes_controller.rb`](./app/controllers/notes_controller.rb) (logika pro `params[:sort_by]` a `order()`), [`app/views/notes/index.html.erb`](./app/views/notes/index.html.erb) (select boxy pro řazení).

16. **Využití stránkování alespoň na 2 místech v aplikaci [2 body]**
    * **Řešeno:** Použit gem `Pagy`.
        1.  [`app/controllers/notes_controller.rb`](./app/controllers/notes_controller.rb) (`@pagy, @notes = pagy(...)`), [`app/views/notes/index.html.erb`](./app/views/notes/index.html.erb) (`<%== pagy_nav(@pagy) %>`)
        2.  [`app/controllers/categories_controller.rb`](./app/controllers/categories_controller.rb) (`@pagy, @categories = pagy(...)`), [`app/views/categories/index.html.erb`](./app/views/categories/index.html.erb) (`<%== pagy_nav(@pagy) %>`)
    * Místo v kódu:
        * [`Gemfile`](./Gemfile) (`gem 'pagy'`)
        * [`app/controllers/application_controller.rb`](./app/controllers/application_controller.rb) (`include Pagy::Backend`)
        * [`app/helpers/application_helper.rb:2`](./app/helpers/application_helper.rb) (`include Pagy::Frontend`)

17. **ActiveRecord dotazy [5 bodů]**
    * **Řešeno:**
        * **a. Využití `where`:** [`app/controllers/notes_controller.rb`](./app/controllers/notes_controller.rb) (filtrování podle priority).
        * **b. Využití `joins`:** [`app/controllers/notes_controller.rb`](./app/controllers/notes_controller.rb) (filtrování podle kategorie).
        * **c. Vyhnutí se N+1 query problému:** [`app/controllers/notes_controller.rb`](./app/controllers/notes_controller.rb) (použití `.includes(:user, :categories, :tags)`).
        * **d. Využití `sum`:** [`app/controllers/notes_controller.rb`](./app/controllers/notes_controller.rb) (`current_user.notes.sum(:priority)`).
        * **e. Využití `count`:** [`app/views/notes/index.html.erb`](./app/views/notes/index.html.erb) (zobrazení `@pagy.count`).

## Spuštění aplikace

1.  Naklonujte repozitář.
2.  Nainstalujte závislosti: `bundle install`
3.  Vytvořte databázi a spusťte migrace: `rails db:create db:migrate`
4.  (Volitelné) Naplňte databázi ukázkovými daty: `rails db:seed`
5.  Spusťte Rails server: `rails server`
6.  Otevřete aplikaci v prohlížeči na adrese `http://localhost:3000`

## Další poznámky

* Pro přihlášení admina: Vytvořte běžného uživatele registrací a pak mu v `rails console` změňte roli:
    ```ruby
    # u = User.find_by(email: 'tvuj_email@example.com')
    # u.admin! # nebo u.update(role: :admin)
    ```