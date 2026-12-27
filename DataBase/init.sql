
-- =====================================================
-- SEA OF GAMES
-- Database schema
-- PostgreSQL
-- =====================================================


-- =====================================================
-- 1
-- Учетные записи пользователей
-- =====================================================

CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    username VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL,
    password_hash TEXT NOT NULL,

    role VARCHAR(20) NOT NULL DEFAULT 'user'
        CHECK (role IN ('user', 'admin')),

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_users_email_unique
    ON users (LOWER(email));

CREATE UNIQUE INDEX IF NOT EXISTS idx_users_username_unique
    ON users (LOWER(username));


-- =====================================================
-- 2
-- Дополнительная информация о пользователях
-- =====================================================

CREATE TABLE IF NOT EXISTS user_profiles (
    user_id UUID PRIMARY KEY
        REFERENCES users(id) ON DELETE CASCADE,

    display_name VARCHAR(100),
    avatar_url TEXT,
    country VARCHAR(100),
    bio TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);


-- =====================================================
-- 3
-- Разработчики и издатели
-- =====================================================

CREATE TABLE IF NOT EXISTS developers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    name VARCHAR(150) NOT NULL UNIQUE,
    description TEXT,
    website_url TEXT,
    logo_url TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);


-- =====================================================
-- 4
-- Каталог игр
-- =====================================================

CREATE TABLE IF NOT EXISTS games (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    developer_id UUID NOT NULL
        REFERENCES developers(id) ON DELETE RESTRICT,

    title VARCHAR(200) NOT NULL,
    slug VARCHAR(220) NOT NULL UNIQUE,
    description TEXT,

    price NUMERIC(10, 2) NOT NULL DEFAULT 0
        CHECK (price >= 0),

    release_date DATE,

    cover_url TEXT,
    banner_url TEXT,

    is_published BOOLEAN NOT NULL DEFAULT FALSE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_games_developer
    ON games(developer_id);

CREATE INDEX IF NOT EXISTS idx_games_title
    ON games(title);

CREATE INDEX IF NOT EXISTS idx_games_published
    ON games(is_published);


-- =====================================================
-- 5
-- Жанры и категории игр
-- =====================================================

CREATE TABLE IF NOT EXISTS categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    name VARCHAR(100) NOT NULL UNIQUE,
    slug VARCHAR(120) NOT NULL UNIQUE,
    description TEXT
);


-- =====================================================
-- 6
-- Связь игр с категориями
-- =====================================================

CREATE TABLE IF NOT EXISTS game_categories (
    game_id UUID NOT NULL
        REFERENCES games(id) ON DELETE CASCADE,

    category_id UUID NOT NULL
        REFERENCES categories(id) ON DELETE CASCADE,

    PRIMARY KEY (game_id, category_id)
);

CREATE INDEX IF NOT EXISTS idx_game_categories_category
    ON game_categories(category_id);


-- =====================================================
-- 7
-- Корзины пользователей
-- =====================================================

CREATE TABLE IF NOT EXISTS carts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL UNIQUE
        REFERENCES users(id) ON DELETE CASCADE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);


-- =====================================================
-- 8
-- Игры в корзинах
-- =====================================================

CREATE TABLE IF NOT EXISTS cart_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    cart_id UUID NOT NULL
        REFERENCES carts(id) ON DELETE CASCADE,

    game_id UUID NOT NULL
        REFERENCES games(id) ON DELETE RESTRICT,

    quantity INTEGER NOT NULL DEFAULT 1
        CHECK (quantity > 0),

    added_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    UNIQUE (cart_id, game_id)
);

CREATE INDEX IF NOT EXISTS idx_cart_items_cart
    ON cart_items(cart_id);


-- =====================================================
-- 9
-- Заказы пользователей
-- =====================================================

CREATE TABLE IF NOT EXISTS orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL
        REFERENCES users(id) ON DELETE RESTRICT,

    status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (
            status IN (
                'pending',
                'paid',
                'cancelled',
                'refunded'
            )
        ),

    total_amount NUMERIC(10, 2) NOT NULL
        CHECK (total_amount >= 0),

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_orders_user
    ON orders(user_id);

CREATE INDEX IF NOT EXISTS idx_orders_status
    ON orders(status);


-- =====================================================
-- 10
-- Состав заказов
-- =====================================================

CREATE TABLE IF NOT EXISTS order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    order_id UUID NOT NULL
        REFERENCES orders(id) ON DELETE CASCADE,

    game_id UUID NOT NULL
        REFERENCES games(id) ON DELETE RESTRICT,

    price_at_purchase NUMERIC(10, 2) NOT NULL
        CHECK (price_at_purchase >= 0),

    quantity INTEGER NOT NULL DEFAULT 1
        CHECK (quantity > 0),

    UNIQUE (order_id, game_id)
);

CREATE INDEX IF NOT EXISTS idx_order_items_order
    ON order_items(order_id);


-- =====================================================
-- 11
-- Игры, принадлежащие пользователям
-- =====================================================

CREATE TABLE IF NOT EXISTS user_libraries (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL
        REFERENCES users(id) ON DELETE CASCADE,

    game_id UUID NOT NULL
        REFERENCES games(id) ON DELETE RESTRICT,

    order_id UUID
        REFERENCES orders(id) ON DELETE SET NULL,

    purchase_price NUMERIC(10, 2) NOT NULL DEFAULT 0
        CHECK (purchase_price >= 0),

    acquired_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    playtime_minutes INTEGER NOT NULL DEFAULT 0
        CHECK (playtime_minutes >= 0),

    UNIQUE (user_id, game_id)
);

CREATE INDEX IF NOT EXISTS idx_user_libraries_user
    ON user_libraries(user_id);


-- =====================================================
-- 12
-- Отзывы пользователей
-- =====================================================

CREATE TABLE IF NOT EXISTS reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL
        REFERENCES users(id) ON DELETE CASCADE,

    game_id UUID NOT NULL
        REFERENCES games(id) ON DELETE RESTRICT,

    rating SMALLINT NOT NULL
        CHECK (rating BETWEEN 1 AND 5),

    content TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    UNIQUE (user_id, game_id)
);

CREATE INDEX IF NOT EXISTS idx_reviews_game
    ON reviews(game_id);


-- =====================================================
-- END OF SCHEMA
-- =====================================================
