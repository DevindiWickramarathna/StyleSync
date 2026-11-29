SELECT current_database();
CREATE TABLE app_user(
 	 user_id BIGINT GEMERATED ALWAYS AS IDENTITY PRIMARY KEY,
	  email VARCHAR(255) NOT NULL UNIQUE,
	  password_hash TEXT NOT NULL,
	  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
	 
);
CREATE TABLE board(
	board_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	user_id BIGINT NOT NULL,
	name varchar(100) NOT NULL,
	created_at TIMESRAMPTZ NOT NULL DEFAULT NOW(),

	CONSTRAINT fk_board_user
		FOREIGN KEY(user_id)
		REFERENCES app_user(user_id)
		ON DELETE CASCADE,

	CONSTRAINT chk_board_name
		CHECK(LENGTH(TRIM(name))>0)

);
CREATE TABLE store(
	store_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	name VARCHAR(150) NOT NULL,
	website_url TEXT,
	contact_no VARCHAR(30),
	location VARCHAR(150),
	created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

	CONSTRAINT chl_store_name
		CHECK (LENGTH(TRIM(name))>0)
);

CREATE TABLE product(
	product_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	store_id BIGINT NOT NULL,
	name VARCHAR(200) NOT NULL,
	description TEXT,
	product_url TEXT NOT NULL,
	image_url TEXT,
	created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

	CONSTRAINT fk_product_store
		FOREIGN KEY (store_id)
		REFERENCES store(store_id)
		ON DELETE RESTRICT,

	CONSTRAINT uq_store_product_url
	 	UNIQUE(store_id,product_url)
);

CREATE TABLE product_variant(
	variant_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	product_id BIGINT NOT NULL,
	size VARCHAR(30) NOT NULL,
	colour VARCHAR(50) NOT NULL,
	price NUMERIC(12,2) NOT NULL,
	currency char(3) NOT NULL DEFAULT 'LKR',
	availability_status VARCHAR(20) NOT NULL DEFAULT 'unknown',
	last_verified_at TIMESTAMPTZ,

	constraint fk_variant_product
	 	foreign key (product_id)
		REFERENCES product(product_id)
		ON DELETE RESTRICT,

	constraint chk_variant_price
		CHECK(price>=0),

	CONSTRAINT chk_variant_availability
		CHECK(availability_status IN
		('in_stock','out_of_stock','unknown')),

	CONSTRAINT uq_product_variant
		UNIQUE (product_id,size,colour)
);

CREATE TABLE saved_item(
	saved_item_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	board_id BIGINT NOT NULL,
	product_id BIGINT NOT NULL,
	saved_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

	CONSTRAINT fk_saved_board
		FOREIGN KEY (board_id)
		REFERENCES board(board_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_saved_product
        FOREIGN KEY (product_id)
        REFERENCES product(product_id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_saved_item
        UNIQUE (board_id, product_id)	
		
);


CREATE TABLE alert_subscription (
    subscription_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    user_id BIGINT NOT NULL,
    variant_id BIGINT NOT NULL,

    enabled BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_alert_user
        FOREIGN KEY (user_id)
        REFERENCES app_user(user_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_alert_variant
        FOREIGN KEY (variant_id)
        REFERENCES product_variant(variant_id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_user_variant
        UNIQUE (user_id, variant_id)
);





