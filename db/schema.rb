# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_10_06_214057) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "action_text_rich_texts", force: :cascade do |t|
    t.string "name", null: false
    t.text "body"
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["record_type", "record_id", "name"], name: "index_action_text_rich_texts_uniqueness", unique: true
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "blog_post_tags", force: :cascade do |t|
    t.bigint "blog_post_id", null: false
    t.bigint "tag_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["blog_post_id", "tag_id"], name: "index_blog_post_tags_on_blog_post_id_and_tag_id", unique: true
    t.index ["blog_post_id"], name: "index_blog_post_tags_on_blog_post_id"
    t.index ["tag_id"], name: "index_blog_post_tags_on_tag_id"
    t.check_constraint "blog_post_id <> tag_id", name: "check_blog_post_tags_no_duplicate"
  end

  create_table "blog_posts", force: :cascade do |t|
    t.string "title"
    t.text "meta_description"
    t.string "meta_title"
    t.text "tags"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.boolean "published", default: true, null: false
    t.string "slug"
    t.integer "view_count", default: 0, null: false
    t.integer "likes_count", default: 0, null: false
    t.bigint "category_id"
    t.index ["category_id", "created_at"], name: "idx_blog_posts_category_published", order: { created_at: :desc }, where: "((published = true) AND (category_id IS NOT NULL))"
    t.index ["category_id"], name: "index_blog_posts_on_category_id"
    t.index ["created_at"], name: "idx_blog_posts_draft_recent", order: :desc, where: "(published = false)"
    t.index ["created_at"], name: "idx_blog_posts_published_recent", order: :desc, where: "(published = true)"
    t.index ["likes_count", "created_at"], name: "idx_blog_posts_liked_published", order: :desc, where: "((published = true) AND (likes_count > 0))"
    t.index ["published", "created_at"], name: "index_blog_posts_on_published_and_created_at"
    t.index ["published"], name: "index_blog_posts_on_published"
    t.index ["slug"], name: "index_blog_posts_on_slug", unique: true
    t.index ["user_id", "created_at"], name: "idx_blog_posts_user_published_recent", order: { created_at: :desc }, where: "(published = true)"
    t.index ["user_id", "published"], name: "index_blog_posts_on_user_id_and_published"
    t.index ["user_id"], name: "index_blog_posts_on_user_id"
    t.index ["view_count", "created_at"], name: "idx_blog_posts_popular_published", order: :desc, where: "((published = true) AND (view_count > 100))"
    t.index ["view_count"], name: "index_blog_posts_on_view_count"
    t.check_constraint "length(TRIM(BOTH FROM title)) > 0", name: "check_blog_posts_title_not_empty"
    t.check_constraint "likes_count >= 0", name: "check_blog_posts_likes_count_positive"
    t.check_constraint "meta_description IS NULL OR length(meta_description) <= 500", name: "check_blog_posts_meta_description_length"
    t.check_constraint "meta_title IS NULL OR length(meta_title::text) <= 255", name: "check_blog_posts_meta_title_length"
    t.check_constraint "view_count >= 0", name: "check_blog_posts_view_count_positive"
  end

  create_table "categories", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.text "description"
    t.string "color", default: "#10b981"
    t.integer "parent_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_categories_on_name", unique: true
    t.index ["parent_id"], name: "index_categories_on_parent_id"
    t.index ["slug"], name: "index_categories_on_slug", unique: true
    t.check_constraint "color::text ~ '^#[0-9A-Fa-f]{6}$'::text", name: "check_categories_color_format"
    t.check_constraint "length(TRIM(BOTH FROM name)) > 0", name: "check_categories_name_not_empty"
    t.check_constraint "length(TRIM(BOTH FROM slug)) > 0", name: "check_categories_slug_not_empty"
    t.check_constraint "parent_id IS NULL OR parent_id <> id", name: "check_categories_no_self_parent"
  end

  create_table "comments", force: :cascade do |t|
    t.text "content"
    t.bigint "user_id", null: false
    t.bigint "blog_post_id", null: false
    t.bigint "parent_id"
    t.boolean "approved"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["blog_post_id", "created_at"], name: "idx_comments_top_level_approved", order: { created_at: :desc }, where: "((parent_id IS NULL) AND (approved = true))"
    t.index ["blog_post_id"], name: "index_comments_on_blog_post_id"
    t.index ["created_at"], name: "idx_comments_approved_recent", order: :desc, where: "(approved = true)"
    t.index ["created_at"], name: "idx_comments_pending_recent", order: :desc, where: "(approved = false)"
    t.index ["parent_id", "created_at"], name: "idx_comments_replies_approved", order: { created_at: :desc }, where: "((parent_id IS NOT NULL) AND (approved = true))"
    t.index ["parent_id"], name: "index_comments_on_parent_id"
    t.index ["user_id"], name: "index_comments_on_user_id"
    t.check_constraint "length(TRIM(BOTH FROM content)) > 0", name: "check_comments_content_not_empty"
    t.check_constraint "length(content) <= 1000", name: "check_comments_content_length"
    t.check_constraint "parent_id IS NULL OR parent_id <> id", name: "check_comments_no_self_reply"
  end

  create_table "likes", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "blog_post_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["blog_post_id"], name: "index_likes_on_blog_post_id"
    t.index ["user_id"], name: "index_likes_on_user_id"
  end

  create_table "tags", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.text "description"
    t.string "color", default: "#3b82f6"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_tags_on_name", unique: true
    t.index ["slug"], name: "index_tags_on_slug", unique: true
    t.check_constraint "color::text ~ '^#[0-9A-Fa-f]{6}$'::text", name: "check_tags_color_format"
    t.check_constraint "length(TRIM(BOTH FROM name)) > 0", name: "check_tags_name_not_empty"
    t.check_constraint "length(TRIM(BOTH FROM slug)) > 0", name: "check_tags_slug_not_empty"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name"
    t.string "role", default: "reader"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "confirmation_sent_at"
    t.string "unconfirmed_email"
    t.datetime "locked_at"
    t.integer "failed_attempts"
    t.string "unlock_token"
    t.text "bio"
    t.string "location"
    t.string "website"
    t.string "twitter"
    t.string "linkedin"
    t.string "github"
    t.index ["confirmation_sent_at"], name: "idx_users_unconfirmed", where: "(confirmed_at IS NULL)"
    t.index ["created_at"], name: "idx_users_active_recent", order: :desc, where: "(locked_at IS NULL)"
    t.index ["email"], name: "idx_users_admin", where: "((role)::text = 'admin'::text)"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["failed_attempts", "locked_at"], name: "idx_users_failed_attempts", order: { failed_attempts: :desc }, where: "(failed_attempts > 0)"
    t.index ["name", "created_at"], name: "idx_users_authors", order: { created_at: :desc }, where: "((role)::text = ANY ((ARRAY['admin'::character varying, 'author'::character varying])::text[]))"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
    t.check_constraint "bio IS NULL OR length(bio) <= 500", name: "check_users_bio_length"
    t.check_constraint "failed_attempts IS NULL OR failed_attempts >= 0", name: "check_users_failed_attempts_positive"
    t.check_constraint "location IS NULL OR length(location::text) <= 100", name: "check_users_location_length"
    t.check_constraint "name IS NULL OR length(TRIM(BOTH FROM name)) > 0", name: "check_users_name_not_empty"
    t.check_constraint "name IS NULL OR length(name::text) <= 50", name: "check_users_name_length"
    t.check_constraint "role::text = ANY (ARRAY['admin'::character varying, 'author'::character varying, 'reader'::character varying]::text[])", name: "check_users_role_valid"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "blog_post_tags", "blog_posts"
  add_foreign_key "blog_post_tags", "tags"
  add_foreign_key "blog_posts", "categories"
  add_foreign_key "blog_posts", "users"
  add_foreign_key "categories", "categories", column: "parent_id"
  add_foreign_key "comments", "blog_posts"
  add_foreign_key "comments", "comments", column: "parent_id"
  add_foreign_key "comments", "users"
  add_foreign_key "likes", "blog_posts"
  add_foreign_key "likes", "users"
end
