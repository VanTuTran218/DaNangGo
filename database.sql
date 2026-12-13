USE [master]
GO
/****** Object:  Database [DaNangGo]    Script Date: 19:40:06 1/12/2026 ******/
IF DB_ID(N'DaNangGo') IS NULL
BEGIN
    CREATE DATABASE [DaNangGo];
END
GO
USE [DaNangGo]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'planner')
    EXEC(N'CREATE SCHEMA [planner]');
GO

/****** Object:  Table [dbo].[accommodation_amenities] ******/
IF OBJECT_ID(N'[dbo].[accommodation_amenities]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[accommodation_amenities](
	[place_id] [int] NOT NULL,
	[amenity_id] [int] NOT NULL,
	CONSTRAINT [pk_accommodation_amenities] PRIMARY KEY CLUSTERED ([place_id] ASC, [amenity_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[accommodations] ******/
IF OBJECT_ID(N'[dbo].[accommodations]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[accommodations](
	[place_id] [int] NOT NULL,
	[place_type] [varchar](20) NOT NULL,
	[accommodation_type] [varchar](20) NOT NULL,
	[star_rating] [tinyint] NULL,
	[check_in_time] [time](7) NULL,
	[check_out_time] [time](7) NULL,
	[accepts_cash] [bit] NULL,
	[accepts_bank_transfer] [bit] NULL,
	CONSTRAINT [PK__accommod__BF2B684A7C8398A5] PRIMARY KEY CLUSTERED ([place_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[ai_place_vectors] ******/
IF OBJECT_ID(N'[dbo].[ai_place_vectors]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[ai_place_vectors](
	[place_id] [int] NOT NULL,
	[content_hash] [varchar](64) NOT NULL,
	[model] [nvarchar](100) NOT NULL,
	[embedding_json] [nvarchar](MAX) NOT NULL,
	[updated_at] [datetime2](7) NOT NULL,
	CONSTRAINT [PK__ai_place__BF2B684AA06C2508] PRIMARY KEY CLUSTERED ([place_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[ai_user_preferences] ******/
IF OBJECT_ID(N'[dbo].[ai_user_preferences]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[ai_user_preferences](
	[user_id] [int] NOT NULL,
	[preference_key] [varchar](40) NOT NULL,
	[consent_source] [varchar](20) NOT NULL,
	[consented_at] [datetime2](7) NOT NULL,
	[updated_at] [datetime2](7) NOT NULL,
	CONSTRAINT [PK_ai_user_preferences] PRIMARY KEY CLUSTERED ([user_id] ASC, [preference_key] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[amenities] ******/
IF OBJECT_ID(N'[dbo].[amenities]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[amenities](
	[amenity_id] [int] IDENTITY(1,1) NOT NULL,
	[name] [nvarchar](100) NOT NULL,
	[icon] [varchar](100) NULL,
	CONSTRAINT [PK__amenitie__E908452D9C199B72] PRIMARY KEY CLUSTERED ([amenity_id] ASC),
	CONSTRAINT [UQ__amenitie__72E12F1B03EE7514] UNIQUE NONCLUSTERED ([name] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[attraction_categories] ******/
IF OBJECT_ID(N'[dbo].[attraction_categories]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[attraction_categories](
	[category_id] [int] IDENTITY(1,1) NOT NULL,
	[name] [nvarchar](100) NOT NULL,
	CONSTRAINT [PK__attracti__D54EE9B40DB30F65] PRIMARY KEY CLUSTERED ([category_id] ASC),
	CONSTRAINT [UQ__attracti__72E12F1B86A65ED0] UNIQUE NONCLUSTERED ([name] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[attractions] ******/
IF OBJECT_ID(N'[dbo].[attractions]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[attractions](
	[place_id] [int] NOT NULL,
	[place_type] [varchar](20) NOT NULL,
	[category_id] [int] NULL,
	[ticket_price] [decimal](18, 0) NOT NULL,
	[visit_duration_minutes] [int] NULL,
	CONSTRAINT [PK__attracti__BF2B684A8AABA034] PRIMARY KEY CLUSTERED ([place_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[booking_items] ******/
IF OBJECT_ID(N'[dbo].[booking_items]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[booking_items](
	[item_id] [int] IDENTITY(1,1) NOT NULL,
	[booking_id] [int] NOT NULL,
	[room_type_id] [int] NULL,
	[menu_item_id] [int] NULL,
	[quantity] [int] NOT NULL,
	[unit_price] [decimal](18, 2) NOT NULL,
	[check_in] [date] NULL,
	[check_out] [date] NULL,
	[visit_date] [date] NULL,
	[party_size] [int] NULL,
	CONSTRAINT [PK__booking___52020FDD0EADFB33] PRIMARY KEY CLUSTERED ([item_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[booking_status_logs] ******/
IF OBJECT_ID(N'[dbo].[booking_status_logs]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[booking_status_logs](
	[log_id] [int] IDENTITY(1,1) NOT NULL,
	[booking_id] [int] NOT NULL,
	[old_status] [nvarchar](20) NULL,
	[new_status] [nvarchar](20) NOT NULL,
	[changed_by] [int] NULL,
	[changed_at] [datetime] NOT NULL,
	CONSTRAINT [PK__booking___9E2397E0E0FE139E] PRIMARY KEY CLUSTERED ([log_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[bookings] ******/
IF OBJECT_ID(N'[dbo].[bookings]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[bookings](
	[booking_id] [int] IDENTITY(1,1) NOT NULL,
	[user_id] [int] NOT NULL,
	[place_id] [int] NULL,
	[booking_type] [nvarchar](20) NOT NULL,
	[status] [nvarchar](20) NOT NULL,
	[total_amount] [decimal](18, 2) NOT NULL,
	[contact_name] [nvarchar](100) NOT NULL,
	[contact_phone] [nvarchar](20) NOT NULL,
	[note] [nvarchar](500) NULL,
	[created_at] [datetime] NOT NULL,
	[updated_at] [datetime] NULL,
	CONSTRAINT [PK__bookings__5DE3A5B1F861BC49] PRIMARY KEY CLUSTERED ([booking_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[chat_message_places] ******/
IF OBJECT_ID(N'[dbo].[chat_message_places]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[chat_message_places](
	[message_id] [bigint] NOT NULL,
	[place_id] [int] NOT NULL,
	CONSTRAINT [pk_chat_message_places] PRIMARY KEY CLUSTERED ([message_id] ASC, [place_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[chat_messages] ******/
IF OBJECT_ID(N'[dbo].[chat_messages]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[chat_messages](
	[message_id] [bigint] IDENTITY(1,1) NOT NULL,
	[session_id] [int] NOT NULL,
	[sender] [varchar](10) NOT NULL,
	[content] [nvarchar](MAX) NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
	[dto_json] [nvarchar](MAX) NULL,
	CONSTRAINT [PK__chat_mes__0BBF6EE613BD2677] PRIMARY KEY CLUSTERED ([message_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[chat_sessions] ******/
IF OBJECT_ID(N'[dbo].[chat_sessions]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[chat_sessions](
	[session_id] [int] IDENTITY(1,1) NOT NULL,
	[user_id] [int] NOT NULL,
	[started_at] [datetime2](7) NOT NULL,
	CONSTRAINT [PK__chat_ses__69B13FDC3A147BA1] PRIMARY KEY CLUSTERED ([session_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[cuisines] ******/
IF OBJECT_ID(N'[dbo].[cuisines]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[cuisines](
	[cuisine_id] [int] IDENTITY(1,1) NOT NULL,
	[name] [nvarchar](100) NOT NULL,
	CONSTRAINT [PK__cuisines__3197C6F4A13C98F7] PRIMARY KEY CLUSTERED ([cuisine_id] ASC),
	CONSTRAINT [UQ__cuisines__72E12F1BFC2DCBE5] UNIQUE NONCLUSTERED ([name] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[districts] ******/
IF OBJECT_ID(N'[dbo].[districts]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[districts](
	[district_id] [int] IDENTITY(1,1) NOT NULL,
	[name] [nvarchar](100) NOT NULL,
	CONSTRAINT [PK__district__2521322BBE495138] PRIMARY KEY CLUSTERED ([district_id] ASC),
	CONSTRAINT [UQ__district__72E12F1B3A5686F9] UNIQUE NONCLUSTERED ([name] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[email_verifications] ******/
IF OBJECT_ID(N'[dbo].[email_verifications]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[email_verifications](
	[id] [bigint] IDENTITY(1,1) NOT NULL,
	[user_id] [int] NOT NULL,
	[code_hash] [varchar](255) NOT NULL,
	[expires_at] [datetime2](7) NOT NULL,
	[attempts] [int] NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
	[last_sent_at] [datetime2](7) NOT NULL,
	[sent_count] [int] NOT NULL,
	[window_start] [datetime2](7) NOT NULL,
	[purpose] [varchar](20) NOT NULL,
	CONSTRAINT [PK_email_verifications] PRIMARY KEY CLUSTERED ([id] ASC),
	CONSTRAINT [UQ_email_verifications_user_id] UNIQUE NONCLUSTERED ([user_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[event_reminders] ******/
IF OBJECT_ID(N'[dbo].[event_reminders]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[event_reminders](
	[reminder_id] [int] IDENTITY(1,1) NOT NULL,
	[event_id] [int] NOT NULL,
	[user_id] [int] NULL,
	[recipient_email] [nvarchar](160) NOT NULL,
	[email_hash] [varchar](64) NOT NULL,
	[recipient_name] [nvarchar](120) NULL,
	[delivery_status] [varchar](20) NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
	[notified_at] [datetime2](7) NULL,
	CONSTRAINT [PK__event_re__E27A36285C167BC0] PRIMARY KEY CLUSTERED ([reminder_id] ASC),
	CONSTRAINT [UQ_event_reminders_event_email] UNIQUE NONCLUSTERED ([event_id] ASC, [email_hash] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[event_submissions] ******/
IF OBJECT_ID(N'[dbo].[event_submissions]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[event_submissions](
	[submission_id] [int] IDENTITY(1,1) NOT NULL,
	[title] [nvarchar](200) NOT NULL,
	[organizer_name] [nvarchar](200) NOT NULL,
	[organizer_contact] [nvarchar](255) NULL,
	[category] [varchar](40) NULL,
	[short_description] [nvarchar](500) NULL,
	[description] [nvarchar](MAX) NULL,
	[location_name] [nvarchar](200) NULL,
	[address] [nvarchar](300) NULL,
	[district] [nvarchar](100) NULL,
	[start_time] [datetime2](7) NULL,
	[end_time] [datetime2](7) NULL,
	[ticket_type] [varchar](30) NOT NULL,
	[ticket_price_display] [nvarchar](100) NULL,
	[ticket_url] [nvarchar](500) NULL,
	[source_url] [nvarchar](500) NULL,
	[cover_image] [nvarchar](500) NULL,
	[status] [varchar](20) NOT NULL,
	[rejection_reason] [nvarchar](500) NULL,
	[approved_event_id] [int] NULL,
	[submitted_by] [int] NULL,
	[reviewed_by] [int] NULL,
	[submitted_at] [datetime2](7) NOT NULL,
	[reviewed_at] [datetime2](7) NULL,
	CONSTRAINT [PK__event_su__9B535595DF7EBD86] PRIMARY KEY CLUSTERED ([submission_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[events] ******/
IF OBJECT_ID(N'[dbo].[events]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[events](
	[event_id] [int] IDENTITY(1,1) NOT NULL,
	[slug] [varchar](180) NOT NULL,
	[title] [nvarchar](200) NOT NULL,
	[cover_image] [nvarchar](500) NULL,
	[short_description] [nvarchar](500) NULL,
	[description] [nvarchar](MAX) NULL,
	[category] [varchar](40) NULL,
	[start_time] [datetime2](7) NULL,
	[end_time] [datetime2](7) NULL,
	[is_all_day] [bit] NOT NULL,
	[place_id] [int] NULL,
	[location_name] [nvarchar](200) NULL,
	[address] [nvarchar](300) NULL,
	[district] [nvarchar](100) NULL,
	[latitude] [decimal](9, 6) NULL,
	[longitude] [decimal](9, 6) NULL,
	[ticket_type] [varchar](30) NOT NULL,
	[ticket_price_display] [nvarchar](100) NULL,
	[ticket_url] [nvarchar](500) NULL,
	[registration_deadline] [datetime2](7) NULL,
	[organizer_name] [nvarchar](200) NULL,
	[organizer_contact] [nvarchar](255) NULL,
	[source_url] [nvarchar](500) NULL,
	[is_featured] [bit] NOT NULL,
	[status] [varchar](20) NOT NULL,
	[reschedule_notice] [nvarchar](500) NULL,
	[created_by] [int] NULL,
	[created_at] [datetime2](7) NOT NULL,
	[updated_at] [datetime2](7) NOT NULL,
	CONSTRAINT [PK__events__2370F727EC1B1048] PRIMARY KEY CLUSTERED ([event_id] ASC),
	CONSTRAINT [UQ_events_slug] UNIQUE NONCLUSTERED ([slug] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[favorites] ******/
IF OBJECT_ID(N'[dbo].[favorites]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[favorites](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[user_id] [int] NOT NULL,
	[place_id] [int] NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
	CONSTRAINT [PK_favorites] PRIMARY KEY CLUSTERED ([id] ASC),
	CONSTRAINT [UQ_favorites_user_place] UNIQUE NONCLUSTERED ([user_id] ASC, [place_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[itineraries] ******/
IF OBJECT_ID(N'[dbo].[itineraries]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[itineraries](
	[itinerary_id] [int] IDENTITY(1,1) NOT NULL,
	[user_id] [int] NOT NULL,
	[title] [nvarchar](150) NULL,
	[start_date] [date] NULL,
	[num_days] [tinyint] NOT NULL,
	[num_people] [tinyint] NOT NULL,
	[budget] [decimal](18, 0) NOT NULL,
	[include_stay] [bit] NOT NULL,
	[include_food] [bit] NOT NULL,
	[include_attractions] [bit] NOT NULL,
	[total_estimated_cost] [decimal](18, 0) NOT NULL,
	[budget_status] [varchar](10) NULL,
	[status] [varchar](15) NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
	[updated_at] [datetime2](7) NULL,
	CONSTRAINT [PK__itinerar__6E8B21D65DFDFC57] PRIMARY KEY CLUSTERED ([itinerary_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[itinerary_alternatives] ******/
IF OBJECT_ID(N'[dbo].[itinerary_alternatives]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[itinerary_alternatives](
	[alt_id] [int] IDENTITY(1,1) NOT NULL,
	[item_id] [int] NOT NULL,
	[alternative_place_id] [int] NOT NULL,
	[alternative_room_type_id] [int] NULL,
	[alternative_menu_item_id] [int] NULL,
	[cost_saving] [decimal](18, 0) NULL,
	[reason] [nvarchar](255) NULL,
	[status] [varchar](10) NOT NULL,
	CONSTRAINT [PK__itinerar__77D19779F4EFC3F5] PRIMARY KEY CLUSTERED ([alt_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[itinerary_catalog_places] ******/
IF OBJECT_ID(N'[dbo].[itinerary_catalog_places]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[itinerary_catalog_places](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[slug] [nvarchar](100) NOT NULL,
	[kind] [nvarchar](20) NOT NULL,
	[name] [nvarchar](200) NOT NULL,
	[description] [nvarchar](1000) NOT NULL,
	[address] [nvarchar](300) NOT NULL,
	[price] [decimal](18, 2) NOT NULL,
	[accommodation_type] [nvarchar](30) NULL,
	[stars] [tinyint] NULL,
	[meal_period] [nvarchar](20) NULL,
	[image_url] [nvarchar](1000) NOT NULL,
	[is_active] [bit] NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
	[opening_time] [time](7) NULL,
	[closing_time] [time](7) NULL,
	[visit_duration_minutes] [smallint] NULL,
	[latitude] [decimal](9, 6) NULL,
	[longitude] [decimal](9, 6) NULL,
	[room_type] [nvarchar](100) NULL,
	[room_capacity] [smallint] NULL,
	[price_basis] [nvarchar](20) NOT NULL,
	CONSTRAINT [PK__itinerar__3213E83FFCAA3DA9] PRIMARY KEY CLUSTERED ([id] ASC),
	CONSTRAINT [UQ__itinerar__32DD1E4C0ACCBE71] UNIQUE NONCLUSTERED ([slug] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[itinerary_catalog_preferences] ******/
IF OBJECT_ID(N'[dbo].[itinerary_catalog_preferences]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[itinerary_catalog_preferences](
	[place_id] [int] NOT NULL,
	[preference] [nvarchar](100) NOT NULL,
	CONSTRAINT [PK__itinerar__B8B275E846AA8EB3] PRIMARY KEY CLUSTERED ([place_id] ASC, [preference] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[itinerary_days] ******/
IF OBJECT_ID(N'[dbo].[itinerary_days]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[itinerary_days](
	[day_id] [int] IDENTITY(1,1) NOT NULL,
	[itinerary_id] [int] NOT NULL,
	[day_number] [tinyint] NOT NULL,
	[day_cost] [decimal](18, 0) NOT NULL,
	CONSTRAINT [PK__itinerar__8B516ABBD4AD64AE] PRIMARY KEY CLUSTERED ([day_id] ASC),
	CONSTRAINT [uq_itin_day] UNIQUE NONCLUSTERED ([itinerary_id] ASC, [day_number] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[itinerary_items] ******/
IF OBJECT_ID(N'[dbo].[itinerary_items]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[itinerary_items](
	[item_id] [int] IDENTITY(1,1) NOT NULL,
	[day_id] [int] NOT NULL,
	[place_id] [int] NOT NULL,
	[item_type] [varchar](10) NOT NULL,
	[room_type_id] [int] NULL,
	[menu_item_id] [int] NULL,
	[quantity] [int] NOT NULL,
	[unit_price] [decimal](18, 0) NOT NULL,
	[estimated_cost] [decimal](18, 0) NOT NULL,
	[start_time] [time](7) NULL,
	[end_time] [time](7) NULL,
	[mode_id] [int] NULL,
	[travel_minutes_from_previous] [int] NULL,
	[travel_cost] [decimal](18, 0) NOT NULL,
	[sort_order] [tinyint] NOT NULL,
	CONSTRAINT [PK__itinerar__52020FDD6D65FECC] PRIMARY KEY CLUSTERED ([item_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[menu_item_tastes] ******/
IF OBJECT_ID(N'[dbo].[menu_item_tastes]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[menu_item_tastes](
	[menu_item_id] [int] NOT NULL,
	[taste_id] [int] NOT NULL,
	CONSTRAINT [pk_menu_item_tastes] PRIMARY KEY CLUSTERED ([menu_item_id] ASC, [taste_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[menu_items] ******/
IF OBJECT_ID(N'[dbo].[menu_items]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[menu_items](
	[menu_item_id] [int] IDENTITY(1,1) NOT NULL,
	[place_id] [int] NOT NULL,
	[name] [nvarchar](150) NOT NULL,
	[description] [nvarchar](500) NULL,
	[price] [decimal](18, 0) NOT NULL,
	[is_available] [bit] NOT NULL,
	[image_url] [varchar](255) NULL,
	[updated_at] [datetime2](7) NULL,
	CONSTRAINT [PK__menu_ite__973431D5330D0A8C] PRIMARY KEY CLUSTERED ([menu_item_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[opening_hours] ******/
IF OBJECT_ID(N'[dbo].[opening_hours]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[opening_hours](
	[opening_id] [int] IDENTITY(1,1) NOT NULL,
	[place_id] [int] NOT NULL,
	[day_of_week] [tinyint] NOT NULL,
	[open_time] [time](7) NOT NULL,
	[close_time] [time](7) NOT NULL,
	CONSTRAINT [PK__opening___E9D1AA2E7629C999] PRIMARY KEY CLUSTERED ([opening_id] ASC),
	CONSTRAINT [uq_open_slot] UNIQUE NONCLUSTERED ([place_id] ASC, [day_of_week] ASC, [open_time] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[partner_profiles] ******/
IF OBJECT_ID(N'[dbo].[partner_profiles]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[partner_profiles](
	[partner_id] [int] IDENTITY(1,1) NOT NULL,
	[user_id] [int] NOT NULL,
	[business_name] [nvarchar](150) NOT NULL,
	[contact_phone] [varchar](20) NULL,
	[address] [nvarchar](255) NULL,
	[approval_status] [varchar](20) NOT NULL,
	[approved_by] [int] NULL,
	[approved_at] [datetime2](7) NULL,
	[service_type] [nvarchar](10) NULL,
	[tax_code] [nvarchar](20) NULL,
	[created_at] [datetime2](7) NOT NULL,
	[rejection_reason] [nvarchar](500) NULL,
	CONSTRAINT [PK__partner___576F1B27BE024B38] PRIMARY KEY CLUSTERED ([partner_id] ASC),
	CONSTRAINT [UQ__partner___B9BE370EA1DE4622] UNIQUE NONCLUSTERED ([user_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[partner_review_replies] ******/
IF OBJECT_ID(N'[dbo].[partner_review_replies]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[partner_review_replies](
	[review_id] [int] NOT NULL,
	[partner_id] [int] NOT NULL,
	[reply_text] [nvarchar](800) NOT NULL,
	[updated_at] [datetime2](7) NOT NULL,
	CONSTRAINT [PK__partner___60883D9021592512] PRIMARY KEY CLUSTERED ([review_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[partner_subscriptions] ******/
IF OBJECT_ID(N'[dbo].[partner_subscriptions]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[partner_subscriptions](
	[subscription_id] [int] IDENTITY(1,1) NOT NULL,
	[transaction_code] [nvarchar](50) NOT NULL,
	[partner_id] [int] NOT NULL,
	[package_id] [int] NOT NULL,
	[package_name] [nvarchar](100) NOT NULL,
	[duration_months] [int] NOT NULL,
	[price] [bigint] NOT NULL,
	[subscription_status] [nvarchar](20) NOT NULL,
	[payment_status] [nvarchar](20) NOT NULL,
	[payment_method] [nvarchar](50) NOT NULL,
	[payment_reference] [nvarchar](100) NULL,
	[payment_proof_note] [nvarchar](500) NULL,
	[payment_submitted_at] [datetime2](7) NULL,
	[start_date] [datetime2](7) NULL,
	[end_date] [datetime2](7) NULL,
	[created_at] [datetime2](7) NOT NULL,
	[confirmed_by] [int] NULL,
	[confirmed_at] [datetime2](7) NULL,
	[rejection_reason] [nvarchar](500) NULL,
	[is_renewal] [bit] NOT NULL,
	[renewed_from_id] [int] NULL,
	CONSTRAINT [PK_partner_subscriptions] PRIMARY KEY CLUSTERED ([subscription_id] ASC),
	CONSTRAINT [UQ_partner_subscriptions_txcode] UNIQUE NONCLUSTERED ([transaction_code] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[password_reset_tokens] ******/
IF OBJECT_ID(N'[dbo].[password_reset_tokens]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[password_reset_tokens](
	[id] [bigint] IDENTITY(1,1) NOT NULL,
	[user_id] [int] NOT NULL,
	[token_hash] [char](64) NOT NULL,
	[expires_at] [datetime2](7) NOT NULL,
	[used_at] [datetime2](7) NULL,
	[created_at] [datetime2](7) NOT NULL,
	CONSTRAINT [PK_password_reset_tokens] PRIMARY KEY CLUSTERED ([id] ASC),
	CONSTRAINT [UQ_password_reset_tokens_token_hash] UNIQUE NONCLUSTERED ([token_hash] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[payments] ******/
IF OBJECT_ID(N'[dbo].[payments]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[payments](
	[payment_id] [int] IDENTITY(1,1) NOT NULL,
	[booking_id] [int] NOT NULL,
	[method] [nvarchar](20) NOT NULL,
	[amount] [decimal](18, 2) NOT NULL,
	[status] [nvarchar](20) NOT NULL,
	[paid_at] [datetime] NULL,
	[reference_code] [nvarchar](100) NULL,
	[created_at] [datetime] NOT NULL,
	CONSTRAINT [PK__payments__ED1FC9EA6BA4078A] PRIMARY KEY CLUSTERED ([payment_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[place_images] ******/
IF OBJECT_ID(N'[dbo].[place_images]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[place_images](
	[image_id] [int] IDENTITY(1,1) NOT NULL,
	[place_id] [int] NOT NULL,
	[image_url] [varchar](255) NOT NULL,
	[is_cover] [bit] NOT NULL,
	CONSTRAINT [PK__place_im__DC9AC95548A639FA] PRIMARY KEY CLUSTERED ([image_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[place_lock_logs] ******/
IF OBJECT_ID(N'[dbo].[place_lock_logs]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[place_lock_logs](
	[log_id] [int] IDENTITY(1,1) NOT NULL,
	[place_id] [int] NOT NULL,
	[reason] [nvarchar](255) NOT NULL,
	[previous_status] [varchar](20) NOT NULL,
	[locked_by] [int] NOT NULL,
	[locked_at] [datetime2](7) NOT NULL,
	[unlocked_by] [int] NULL,
	[unlocked_at] [datetime2](7) NULL,
	CONSTRAINT [PK__place_lo__9E2397E067433D8B] PRIMARY KEY CLUSTERED ([log_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[places] ******/
IF OBJECT_ID(N'[dbo].[places]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[places](
	[place_id] [int] IDENTITY(1,1) NOT NULL,
	[place_type] [varchar](20) NOT NULL,
	[name] [nvarchar](200) NOT NULL,
	[description] [nvarchar](MAX) NULL,
	[address] [nvarchar](255) NULL,
	[district_id] [int] NULL,
	[latitude] [decimal](9, 6) NULL,
	[longitude] [decimal](9, 6) NULL,
	[phone] [varchar](20) NULL,
	[website] [varchar](255) NULL,
	[partner_id] [int] NULL,
	[avg_rating] [decimal](2, 1) NOT NULL,
	[review_count] [int] NOT NULL,
	[view_count] [int] NOT NULL,
	[promo_label] [nvarchar](50) NULL,
	[status] [varchar](20) NOT NULL,
	[verified_at] [datetime2](7) NULL,
	[created_at] [datetime2](7) NOT NULL,
	[updated_at] [datetime2](7) NULL,
	[booking_url] [nvarchar](500) NULL,
	[reference_key] [varchar](100) NULL,
	[reference_source_url] [nvarchar](1000) NULL,
	[reference_checked_at] [date] NULL,
	CONSTRAINT [PK__places__BF2B684AC8CC7801] PRIMARY KEY CLUSTERED ([place_id] ASC),
	CONSTRAINT [uq_places_id_type] UNIQUE NONCLUSTERED ([place_id] ASC, [place_type] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[public_catalog_change_log] ******/
IF OBJECT_ID(N'[dbo].[public_catalog_change_log]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[public_catalog_change_log](
	[batch_id] [uniqueidentifier] NOT NULL,
	[place_id] [int] NOT NULL,
	[previous_status] [varchar](20) NOT NULL,
	[new_status] [varchar](20) NOT NULL,
	[reason] [nvarchar](300) NOT NULL,
	[changed_at] [datetime2](7) NOT NULL,
	CONSTRAINT [PK__public_c__600EB2B5E76B3046] PRIMARY KEY CLUSTERED ([batch_id] ASC, [place_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[public_place_provenance] ******/
IF OBJECT_ID(N'[dbo].[public_place_provenance]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[public_place_provenance](
	[place_id] [int] NOT NULL,
	[facts_json] [nvarchar](MAX) NOT NULL,
	[updated_at] [datetime2](7) NOT NULL,
	CONSTRAINT [PK__public_p__BF2B684A73A68D1F] PRIMARY KEY CLUSTERED ([place_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[public_stay_details] ******/
IF OBJECT_ID(N'[dbo].[public_stay_details]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[public_stay_details](
	[place_id] [int] NOT NULL,
	[facts_json] [nvarchar](MAX) NOT NULL,
	[updated_at] [datetime2](7) NOT NULL,
	CONSTRAINT [PK__public_s__BF2B684AD05FC3E9] PRIMARY KEY CLUSTERED ([place_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[refresh_tokens] ******/
IF OBJECT_ID(N'[dbo].[refresh_tokens]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[refresh_tokens](
	[token_id] [bigint] IDENTITY(1,1) NOT NULL,
	[user_id] [int] NOT NULL,
	[token_hash] [char](64) NOT NULL,
	[expires_at] [datetime2](7) NOT NULL,
	[revoked_at] [datetime2](7) NULL,
	[user_agent] [nvarchar](255) NULL,
	[ip] [nvarchar](45) NULL,
	[created_at] [datetime2](7) NOT NULL,
	CONSTRAINT [PK_refresh_tokens] PRIMARY KEY CLUSTERED ([token_id] ASC),
	CONSTRAINT [UQ_refresh_tokens_token_hash] UNIQUE NONCLUSTERED ([token_hash] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[restaurants] ******/
IF OBJECT_ID(N'[dbo].[restaurants]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[restaurants](
	[place_id] [int] NOT NULL,
	[place_type] [varchar](20) NOT NULL,
	[cuisine_id] [int] NULL,
	[price_min] [decimal](18, 0) NULL,
	[price_max] [decimal](18, 0) NULL,
	CONSTRAINT [PK__restaura__BF2B684A903AFB6C] PRIMARY KEY CLUSTERED ([place_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[review_cooldowns] ******/
IF OBJECT_ID(N'[dbo].[review_cooldowns]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[review_cooldowns](
	[user_id] [int] NOT NULL,
	[place_id] [int] NOT NULL,
	[last_reviewed_at] [datetime2](7) NOT NULL,
	CONSTRAINT [pk_review_cooldowns] PRIMARY KEY CLUSTERED ([user_id] ASC, [place_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[review_images] ******/
IF OBJECT_ID(N'[dbo].[review_images]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[review_images](
	[image_id] [int] IDENTITY(1,1) NOT NULL,
	[review_id] [int] NOT NULL,
	[image_order] [tinyint] NOT NULL,
	[mime_type] [varchar](20) NOT NULL,
	[image_data] [varbinary](MAX) NOT NULL,
	CONSTRAINT [pk_review_images] PRIMARY KEY CLUSTERED ([image_id] ASC),
	CONSTRAINT [uq_review_images_order] UNIQUE NONCLUSTERED ([review_id] ASC, [image_order] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[reviews] ******/
IF OBJECT_ID(N'[dbo].[reviews]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[reviews](
	[review_id] [int] IDENTITY(1,1) NOT NULL,
	[user_id] [int] NOT NULL,
	[place_id] [int] NOT NULL,
	[rating] [tinyint] NOT NULL,
	[comment] [nvarchar](1000) NULL,
	[status] [varchar](20) NOT NULL,
	[moderated_by] [int] NULL,
	[moderated_at] [datetime2](7) NULL,
	[created_at] [datetime2](7) NOT NULL,
	[updated_at] [datetime2](7) NULL,
	CONSTRAINT [PK__reviews__60883D9011175944] PRIMARY KEY CLUSTERED ([review_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[roles] ******/
IF OBJECT_ID(N'[dbo].[roles]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[roles](
	[role_id] [int] IDENTITY(1,1) NOT NULL,
	[role_name] [varchar](30) NOT NULL,
	CONSTRAINT [PK__roles__760965CCABCCB6DE] PRIMARY KEY CLUSTERED ([role_id] ASC),
	CONSTRAINT [UQ__roles__783254B14DE4CED6] UNIQUE NONCLUSTERED ([role_name] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[room_types] ******/
IF OBJECT_ID(N'[dbo].[room_types]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[room_types](
	[room_type_id] [int] IDENTITY(1,1) NOT NULL,
	[place_id] [int] NOT NULL,
	[name] [nvarchar](100) NOT NULL,
	[capacity] [tinyint] NULL,
	[price_per_night] [decimal](18, 0) NOT NULL,
	[original_price] [decimal](18, 0) NULL,
	[status] [varchar](20) NOT NULL,
	[updated_at] [datetime2](7) NULL,
	[room_count] [int] NOT NULL,
	CONSTRAINT [PK__room_typ__42395E848702C4F9] PRIMARY KEY CLUSTERED ([room_type_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[route_cache] ******/
IF OBJECT_ID(N'[dbo].[route_cache]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[route_cache](
	[route_id] [int] IDENTITY(1,1) NOT NULL,
	[from_place_id] [int] NOT NULL,
	[to_place_id] [int] NOT NULL,
	[mode_id] [int] NOT NULL,
	[distance_km] [decimal](8, 2) NULL,
	[duration_minutes] [int] NULL,
	[estimated_cost] [decimal](18, 0) NULL,
	[cached_at] [datetime2](7) NOT NULL,
	CONSTRAINT [PK__route_ca__28F706FE03B2DA0B] PRIMARY KEY CLUSTERED ([route_id] ASC),
	CONSTRAINT [uq_route] UNIQUE NONCLUSTERED ([from_place_id] ASC, [to_place_id] ASC, [mode_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[sepay_webhook_transactions] ******/
IF OBJECT_ID(N'[dbo].[sepay_webhook_transactions]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[sepay_webhook_transactions](
	[sepay_id] [bigint] NOT NULL,
	[transaction_code] [nvarchar](50) NULL,
	[transfer_type] [nvarchar](10) NOT NULL,
	[transfer_amount] [bigint] NOT NULL,
	[reference_code] [nvarchar](255) NULL,
	[transaction_date] [nvarchar](40) NULL,
	[processing_status] [nvarchar](30) NOT NULL,
	[processing_note] [nvarchar](500) NULL,
	[raw_payload] [nvarchar](MAX) NOT NULL,
	[received_at] [datetime2](7) NOT NULL,
	[processed_at] [datetime2](7) NULL,
	CONSTRAINT [PK_sepay_webhook_transactions] PRIMARY KEY CLUSTERED ([sepay_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[subscription_packages] ******/
IF OBJECT_ID(N'[dbo].[subscription_packages]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[subscription_packages](
	[package_id] [int] IDENTITY(1,1) NOT NULL,
	[package_code] [varchar](50) NOT NULL,
	[name] [nvarchar](100) NOT NULL,
	[duration_months] [int] NOT NULL,
	[price] [bigint] NOT NULL,
	[description] [nvarchar](500) NULL,
	[is_active] [bit] NOT NULL,
	[sort_order] [int] NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
	[updated_at] [datetime2](7) NULL,
	CONSTRAINT [PK_subscription_packages] PRIMARY KEY CLUSTERED ([package_id] ASC),
	CONSTRAINT [UQ_subscription_packages_code] UNIQUE NONCLUSTERED ([package_code] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[subscription_status_logs] ******/
IF OBJECT_ID(N'[dbo].[subscription_status_logs]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[subscription_status_logs](
	[log_id] [int] IDENTITY(1,1) NOT NULL,
	[subscription_id] [int] NOT NULL,
	[previous_status] [nvarchar](50) NULL,
	[new_status] [nvarchar](50) NOT NULL,
	[action_by_user_id] [int] NULL,
	[created_at] [datetime2](7) NOT NULL,
	[note] [nvarchar](500) NULL,
	CONSTRAINT [PK_subscription_status_logs] PRIMARY KEY CLUSTERED ([log_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[survey_answer_options] ******/
IF OBJECT_ID(N'[dbo].[survey_answer_options]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[survey_answer_options](
	[answer_id] [int] NOT NULL,
	[option_id] [int] NOT NULL,
	CONSTRAINT [PK__survey_a__9C3CEFF99124DA6C] PRIMARY KEY CLUSTERED ([answer_id] ASC, [option_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[survey_answers] ******/
IF OBJECT_ID(N'[dbo].[survey_answers]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[survey_answers](
	[answer_id] [int] IDENTITY(1,1) NOT NULL,
	[response_id] [int] NOT NULL,
	[question_id] [int] NOT NULL,
	[option_id] [int] NULL,
	[answer_text] [nvarchar](1000) NULL,
	[answer_score] [tinyint] NULL,
	[answer_number] [decimal](18, 2) NULL,
	CONSTRAINT [PK__survey_a__3372431835668B6C] PRIMARY KEY CLUSTERED ([answer_id] ASC),
	CONSTRAINT [uq_sa_response_question] UNIQUE NONCLUSTERED ([response_id] ASC, [question_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[survey_appreciation_deliveries] ******/
IF OBJECT_ID(N'[dbo].[survey_appreciation_deliveries]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[survey_appreciation_deliveries](
	[delivery_id] [int] IDENTITY(1,1) NOT NULL,
	[response_id] [int] NOT NULL,
	[certificate_code] [varchar](32) NOT NULL,
	[email_hash] [varchar](64) NOT NULL,
	[masked_email] [nvarchar](160) NOT NULL,
	[recipient_name] [nvarchar](120) NOT NULL,
	[origin_label] [nvarchar](120) NULL,
	[stay_duration_label] [nvarchar](80) NULL,
	[satisfaction_score] [tinyint] NULL,
	[nps_score] [tinyint] NULL,
	[reward_code] [varchar](32) NOT NULL,
	[delivery_status] [varchar](20) NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
	[sent_at] [datetime2](7) NULL,
	CONSTRAINT [PK__survey_a__1C5CF4F541E27712] PRIMARY KEY CLUSTERED ([delivery_id] ASC),
	CONSTRAINT [UQ_survey_appreciation_cert] UNIQUE NONCLUSTERED ([certificate_code] ASC),
	CONSTRAINT [UQ_survey_appreciation_response] UNIQUE NONCLUSTERED ([response_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[survey_question_options] ******/
IF OBJECT_ID(N'[dbo].[survey_question_options]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[survey_question_options](
	[option_id] [int] IDENTITY(1,1) NOT NULL,
	[question_id] [int] NOT NULL,
	[option_text] [nvarchar](200) NOT NULL,
	[sort_order] [tinyint] NULL,
	[option_code] [varchar](80) NULL,
	CONSTRAINT [PK__survey_q__F4EACE1BFF994D11] PRIMARY KEY CLUSTERED ([option_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[survey_questions] ******/
IF OBJECT_ID(N'[dbo].[survey_questions]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[survey_questions](
	[question_id] [int] IDENTITY(1,1) NOT NULL,
	[survey_id] [int] NOT NULL,
	[content] [nvarchar](500) NOT NULL,
	[question_type] [varchar](20) NOT NULL,
	[is_required] [bit] NOT NULL,
	[sort_order] [tinyint] NULL,
	[question_code] [varchar](80) NULL,
	[answer_kind] [varchar](20) NULL,
	[max_choices] [tinyint] NOT NULL,
	[min_number] [decimal](18, 2) NULL,
	[max_number] [decimal](18, 2) NULL,
	CONSTRAINT [PK__survey_q__2EC215493D723354] PRIMARY KEY CLUSTERED ([question_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[survey_responses] ******/
IF OBJECT_ID(N'[dbo].[survey_responses]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[survey_responses](
	[response_id] [int] IDENTITY(1,1) NOT NULL,
	[survey_id] [int] NOT NULL,
	[user_id] [int] NULL,
	[place_id] [int] NULL,
	[itinerary_id] [int] NULL,
	[status] [varchar](10) NOT NULL,
	[sent_at] [datetime2](7) NOT NULL,
	[submitted_at] [datetime2](7) NULL,
	[request_id] [uniqueidentifier] NULL,
	[payload_hash] [varchar](64) NULL,
	[consent_agreed] [bit] NOT NULL,
	CONSTRAINT [PK__survey_r__EBECD8969B90B283] PRIMARY KEY CLUSTERED ([response_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[survey_trip_invitations] ******/
IF OBJECT_ID(N'[dbo].[survey_trip_invitations]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[survey_trip_invitations](
	[invitation_id] [int] IDENTITY(1,1) NOT NULL,
	[itinerary_id] [bigint] NOT NULL,
	[user_id] [int] NOT NULL,
	[email_hash] [varchar](64) NOT NULL,
	[masked_email] [nvarchar](160) NOT NULL,
	[itinerary_title] [nvarchar](200) NOT NULL,
	[trip_end_date] [date] NOT NULL,
	[delivery_status] [varchar](20) NOT NULL,
	[sent_at] [datetime2](7) NOT NULL,
	CONSTRAINT [PK__survey_t__94B74D7C90DF91E2] PRIMARY KEY CLUSTERED ([invitation_id] ASC),
	CONSTRAINT [UQ_survey_trip_invitation_itinerary] UNIQUE NONCLUSTERED ([itinerary_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[surveys] ******/
IF OBJECT_ID(N'[dbo].[surveys]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[surveys](
	[survey_id] [int] IDENTITY(1,1) NOT NULL,
	[title] [nvarchar](200) NOT NULL,
	[description] [nvarchar](500) NULL,
	[target_role] [varchar](10) NOT NULL,
	[status] [varchar](20) NOT NULL,
	[created_by] [int] NULL,
	[created_at] [datetime2](7) NOT NULL,
	[expires_at] [datetime2](7) NULL,
	[survey_code] [varchar](80) NULL,
	[is_deleted] [bit] NOT NULL,
	CONSTRAINT [PK__surveys__9DC31A071758E415] PRIMARY KEY CLUSTERED ([survey_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[system_settings] ******/
IF OBJECT_ID(N'[dbo].[system_settings]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[system_settings](
	[setting_key] [varchar](100) NOT NULL,
	[setting_value] [nvarchar](500) NOT NULL,
	[description] [nvarchar](255) NULL,
	[updated_by] [int] NULL,
	[updated_at] [datetime2](7) NOT NULL,
	CONSTRAINT [PK__system_s__0DFAC426789CF5DC] PRIMARY KEY CLUSTERED ([setting_key] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[tastes] ******/
IF OBJECT_ID(N'[dbo].[tastes]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[tastes](
	[taste_id] [int] IDENTITY(1,1) NOT NULL,
	[name] [nvarchar](50) NOT NULL,
	CONSTRAINT [PK__tastes__E9D3142E60A08ACA] PRIMARY KEY CLUSTERED ([taste_id] ASC),
	CONSTRAINT [UQ__tastes__72E12F1BE2FB37F6] UNIQUE NONCLUSTERED ([name] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[transport_modes] ******/
IF OBJECT_ID(N'[dbo].[transport_modes]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[transport_modes](
	[mode_id] [int] IDENTITY(1,1) NOT NULL,
	[code] [varchar](20) NOT NULL,
	[name] [nvarchar](50) NOT NULL,
	[cost_per_km] [decimal](18, 0) NOT NULL,
	CONSTRAINT [PK__transpor__33C24C6EFE19D64A] PRIMARY KEY CLUSTERED ([mode_id] ASC),
	CONSTRAINT [UQ__transpor__357D4CF9DF1BACA1] UNIQUE NONCLUSTERED ([code] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[user_favorites] ******/
IF OBJECT_ID(N'[dbo].[user_favorites]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[user_favorites](
	[user_id] [int] NOT NULL,
	[place_id] [int] NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
	CONSTRAINT [pk_user_favorites] PRIMARY KEY CLUSTERED ([user_id] ASC, [place_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[user_itinerary_preferences] ******/
IF OBJECT_ID(N'[dbo].[user_itinerary_preferences]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[user_itinerary_preferences](
	[user_id] [int] NOT NULL,
	[preferences_json] [nvarchar](MAX) NOT NULL,
	[updated_at] [datetime2](7) NOT NULL,
	CONSTRAINT [PK__user_iti__B9BE370F67DB82C9] PRIMARY KEY CLUSTERED ([user_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[user_memberships] ******/
IF OBJECT_ID(N'[dbo].[user_memberships]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[user_memberships](
	[user_id] [int] NOT NULL,
	[tier_id] [int] NOT NULL,
	[points] [int] NOT NULL,
	[joined_at] [datetime2](7) NOT NULL,
	CONSTRAINT [PK__user_mem__B9BE370F625ED431] PRIMARY KEY CLUSTERED ([user_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[user_preferences] ******/
IF OBJECT_ID(N'[dbo].[user_preferences]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[user_preferences](
	[user_id] [int] NOT NULL,
	[preferred_cuisine_id] [int] NULL,
	[preferred_taste_id] [int] NULL,
	[preferred_category_id] [int] NULL,
	[default_budget_per_day] [decimal](18, 0) NULL,
	CONSTRAINT [PK__user_pre__B9BE370F51C5EA33] PRIMARY KEY CLUSTERED ([user_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[users] ******/
IF OBJECT_ID(N'[dbo].[users]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[users](
	[user_id] [int] IDENTITY(1,1) NOT NULL,
	[role_id] [int] NOT NULL,
	[full_name] [nvarchar](100) NOT NULL,
	[email] [varchar](150) NOT NULL,
	[password_hash] [varchar](255) NOT NULL,
	[phone] [varchar](20) NULL,
	[date_of_birth] [date] NULL,
	[avatar_url] [varchar](255) NULL,
	[status] [varchar](20) NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
	[updated_at] [datetime2](7) NULL,
	[public_id] [nvarchar](20) NOT NULL,
	[email_verified] [bit] NOT NULL,
	[failed_login_count] [int] NOT NULL,
	[locked_until] [datetime2](7) NULL,
	[last_login_at] [datetime2](7) NULL,
	[admin_locked] [bit] NOT NULL,
	CONSTRAINT [PK__users__B9BE370F5257AB9B] PRIMARY KEY CLUSTERED ([user_id] ASC),
	CONSTRAINT [UQ__users__AB6E6164C1334B16] UNIQUE NONCLUSTERED ([email] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[vip_offers] ******/
IF OBJECT_ID(N'[dbo].[vip_offers]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[vip_offers](
	[offer_id] [int] IDENTITY(1,1) NOT NULL,
	[code] [varchar](30) NOT NULL,
	[title] [nvarchar](150) NOT NULL,
	[description] [nvarchar](500) NULL,
	[min_tier_id] [int] NULL,
	[discount_percent] [decimal](5, 2) NULL,
	[valid_until] [date] NULL,
	[is_active] [bit] NOT NULL,
	CONSTRAINT [PK__vip_offe__03D37AC2D4553E1C] PRIMARY KEY CLUSTERED ([offer_id] ASC),
	CONSTRAINT [UQ__vip_offe__357D4CF9A98429E7] UNIQUE NONCLUSTERED ([code] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [dbo].[vip_tiers] ******/
IF OBJECT_ID(N'[dbo].[vip_tiers]', N'U') IS NULL
BEGIN
CREATE TABLE [dbo].[vip_tiers](
	[tier_id] [int] IDENTITY(1,1) NOT NULL,
	[code] [varchar](20) NOT NULL,
	[name] [nvarchar](50) NOT NULL,
	[min_points] [int] NOT NULL,
	[benefits] [nvarchar](MAX) NULL,
	CONSTRAINT [PK__vip_tier__9D52AF9C9605FF04] PRIMARY KEY CLUSTERED ([tier_id] ASC),
	CONSTRAINT [UQ__vip_tier__357D4CF99E0F80AC] UNIQUE NONCLUSTERED ([code] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [planner].[itineraries] ******/
IF OBJECT_ID(N'[planner].[itineraries]', N'U') IS NULL
BEGIN
CREATE TABLE [planner].[itineraries](
	[id] [bigint] IDENTITY(1,1) NOT NULL,
	[user_id] [int] NOT NULL,
	[title] [nvarchar](200) NOT NULL,
	[status] [nvarchar](20) NOT NULL,
	[generation_input_json] [nvarchar](MAX) NOT NULL,
	[notices_json] [nvarchar](MAX) NOT NULL,
	[recommendations_json] [nvarchar](MAX) NOT NULL,
	[algorithm_version] [nvarchar](50) NOT NULL,
	[generated_at] [datetime2](7) NOT NULL,
	[start_date] [date] NOT NULL,
	[day_count] [tinyint] NOT NULL,
	[guest_count] [int] NOT NULL,
	[needs_json] [nvarchar](MAX) NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
	[updated_at] [datetime2](7) NULL,
	CONSTRAINT [PK__itinerar__3213E83F0356C884] PRIMARY KEY CLUSTERED ([id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [planner].[itinerary_budgets] ******/
IF OBJECT_ID(N'[planner].[itinerary_budgets]', N'U') IS NULL
BEGIN
CREATE TABLE [planner].[itinerary_budgets](
	[itinerary_id] [bigint] NOT NULL,
	[currency] [char](3) NOT NULL,
	[budget_amount] [decimal](18, 2) NOT NULL,
	[estimated_total] [decimal](18, 2) NOT NULL,
	[remaining_budget] [decimal](18, 2) NOT NULL,
	[over_budget_amount] [decimal](18, 2) NOT NULL,
	[budget_status] [nvarchar](20) NOT NULL,
	[accommodation_cost] [decimal](18, 2) NOT NULL,
	[food_cost] [decimal](18, 2) NOT NULL,
	[transport_cost] [decimal](18, 2) NOT NULL,
	[attractions_cost] [decimal](18, 2) NOT NULL,
	[entertainment_cost] [decimal](18, 2) NOT NULL,
	[contingency_cost] [decimal](18, 2) NOT NULL,
	CONSTRAINT [PK__itinerar__6E8B21D64C1B9D70] PRIMARY KEY CLUSTERED ([itinerary_id] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [planner].[itinerary_items] ******/
IF OBJECT_ID(N'[planner].[itinerary_items]', N'U') IS NULL
BEGIN
CREATE TABLE [planner].[itinerary_items](
	[id] [bigint] IDENTITY(1,1) NOT NULL,
	[itinerary_id] [bigint] NOT NULL,
	[day_number] [tinyint] NOT NULL,
	[sequence_number] [smallint] NOT NULL,
	[item_key] [nvarchar](100) NOT NULL,
	[scheduled_time] [time](0) NOT NULL,
	[item_type] [nvarchar](20) NOT NULL,
	[title] [nvarchar](300) NOT NULL,
	[description] [nvarchar](2000) NOT NULL,
	[location] [nvarchar](500) NULL,
	[image_url] [nvarchar](1000) NULL,
	[estimated_cost] [decimal](18, 2) NOT NULL,
	[catalog_place_id] [int] NULL,
	[unit_price] [decimal](18, 2) NOT NULL,
	[quantity] [int] NOT NULL,
	[duration_minutes] [smallint] NULL,
	[travel_minutes] [smallint] NULL,
	CONSTRAINT [PK__itinerar__3213E83F46FF613C] PRIMARY KEY CLUSTERED ([id] ASC),
	CONSTRAINT [UQ__itinerar__9DF1502015D19333] UNIQUE NONCLUSTERED ([itinerary_id] ASC, [item_key] ASC),
	CONSTRAINT [UQ__itinerar__C6EBFBBDDD922976] UNIQUE NONCLUSTERED ([itinerary_id] ASC, [day_number] ASC, [sequence_number] ASC)
) ON [PRIMARY]
END
GO
/****** Object:  Table [planner].[itinerary_training_data] ******/
IF OBJECT_ID(N'[planner].[itinerary_training_data]', N'U') IS NULL
BEGIN
CREATE TABLE [planner].[itinerary_training_data](
	[id] [bigint] IDENTITY(1,1) NOT NULL,
	[input_json] [nvarchar](MAX) NOT NULL,
	[output_json] [nvarchar](MAX) NOT NULL,
	[algorithm_version] [nvarchar](50) NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
	CONSTRAINT [PK__itinerar__3213E83FA4214EE3] PRIMARY KEY CLUSTERED ([id] ASC)
) ON [PRIMARY]
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[accommodations]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[accommodations]'), N'place_type', 'ColumnId'))
    ALTER TABLE [dbo].[accommodations] ADD CONSTRAINT [df_acc_type] DEFAULT ('ACCOMMODATION') FOR [place_type];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[accommodations]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[accommodations]'), N'accepts_cash', 'ColumnId'))
    ALTER TABLE [dbo].[accommodations] ADD CONSTRAINT [DF__accommoda__accep__18EBB532] DEFAULT ((1)) FOR [accepts_cash];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[accommodations]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[accommodations]'), N'accepts_bank_transfer', 'ColumnId'))
    ALTER TABLE [dbo].[accommodations] ADD CONSTRAINT [DF__accommoda__accep__19DFD96B] DEFAULT ((1)) FOR [accepts_bank_transfer];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[ai_place_vectors]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[ai_place_vectors]'), N'updated_at', 'ColumnId'))
    ALTER TABLE [dbo].[ai_place_vectors] ADD CONSTRAINT [DF__ai_place___updat__731B1205] DEFAULT (sysutcdatetime()) FOR [updated_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[ai_user_preferences]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[ai_user_preferences]'), N'consented_at', 'ColumnId'))
    ALTER TABLE [dbo].[ai_user_preferences] ADD CONSTRAINT [DF__ai_user_p__conse__07E124C1] DEFAULT (sysutcdatetime()) FOR [consented_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[ai_user_preferences]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[ai_user_preferences]'), N'updated_at', 'ColumnId'))
    ALTER TABLE [dbo].[ai_user_preferences] ADD CONSTRAINT [DF__ai_user_p__updat__08D548FA] DEFAULT (sysutcdatetime()) FOR [updated_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[attractions]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[attractions]'), N'place_type', 'ColumnId'))
    ALTER TABLE [dbo].[attractions] ADD CONSTRAINT [df_attr_type] DEFAULT ('ATTRACTION') FOR [place_type];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[attractions]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[attractions]'), N'ticket_price', 'ColumnId'))
    ALTER TABLE [dbo].[attractions] ADD CONSTRAINT [DF__attractio__ticke__1BC821DD] DEFAULT ((0)) FOR [ticket_price];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[booking_items]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[booking_items]'), N'quantity', 'ColumnId'))
    ALTER TABLE [dbo].[booking_items] ADD CONSTRAINT [DF__booking_i__quant__1CBC4616] DEFAULT ((1)) FOR [quantity];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[booking_items]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[booking_items]'), N'unit_price', 'ColumnId'))
    ALTER TABLE [dbo].[booking_items] ADD CONSTRAINT [DF__booking_i__unit___1DB06A4F] DEFAULT ((0)) FOR [unit_price];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[booking_status_logs]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[booking_status_logs]'), N'changed_at', 'ColumnId'))
    ALTER TABLE [dbo].[booking_status_logs] ADD CONSTRAINT [DF__booking_s__chang__1EA48E88] DEFAULT (getdate()) FOR [changed_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[bookings]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[bookings]'), N'status', 'ColumnId'))
    ALTER TABLE [dbo].[bookings] ADD CONSTRAINT [DF__bookings__status__1F98B2C1] DEFAULT ('PENDING') FOR [status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[bookings]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[bookings]'), N'total_amount', 'ColumnId'))
    ALTER TABLE [dbo].[bookings] ADD CONSTRAINT [DF__bookings__total___208CD6FA] DEFAULT ((0)) FOR [total_amount];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[bookings]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[bookings]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[bookings] ADD CONSTRAINT [DF__bookings__create__2180FB33] DEFAULT (getdate()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[chat_messages]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[chat_messages]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[chat_messages] ADD CONSTRAINT [DF__chat_mess__creat__22751F6C] DEFAULT (sysdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[chat_sessions]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[chat_sessions]'), N'started_at', 'ColumnId'))
    ALTER TABLE [dbo].[chat_sessions] ADD CONSTRAINT [DF__chat_sess__start__236943A5] DEFAULT (sysdatetime()) FOR [started_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[email_verifications]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[email_verifications]'), N'attempts', 'ColumnId'))
    ALTER TABLE [dbo].[email_verifications] ADD CONSTRAINT [DF_ev_attempts] DEFAULT ((0)) FOR [attempts];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[email_verifications]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[email_verifications]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[email_verifications] ADD CONSTRAINT [DF_ev_created_at] DEFAULT (sysutcdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[email_verifications]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[email_verifications]'), N'last_sent_at', 'ColumnId'))
    ALTER TABLE [dbo].[email_verifications] ADD CONSTRAINT [DF_ev_last_sent_at] DEFAULT (sysutcdatetime()) FOR [last_sent_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[email_verifications]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[email_verifications]'), N'sent_count', 'ColumnId'))
    ALTER TABLE [dbo].[email_verifications] ADD CONSTRAINT [DF_ev_sent_count] DEFAULT ((1)) FOR [sent_count];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[email_verifications]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[email_verifications]'), N'window_start', 'ColumnId'))
    ALTER TABLE [dbo].[email_verifications] ADD CONSTRAINT [DF_ev_window_start] DEFAULT (sysutcdatetime()) FOR [window_start];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[email_verifications]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[email_verifications]'), N'purpose', 'ColumnId'))
    ALTER TABLE [dbo].[email_verifications] ADD CONSTRAINT [DF_ev_purpose] DEFAULT ('verify_email') FOR [purpose];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[event_reminders]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[event_reminders]'), N'delivery_status', 'ColumnId'))
    ALTER TABLE [dbo].[event_reminders] ADD CONSTRAINT [DF__event_rem__deliv__7B4643B2] DEFAULT ('PENDING') FOR [delivery_status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[event_reminders]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[event_reminders]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[event_reminders] ADD CONSTRAINT [DF__event_rem__creat__7C3A67EB] DEFAULT (sysutcdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[event_submissions]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[event_submissions]'), N'category', 'ColumnId'))
    ALTER TABLE [dbo].[event_submissions] ADD CONSTRAINT [DF__event_sub__categ__5EAA0504] DEFAULT ('FESTIVAL') FOR [category];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[event_submissions]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[event_submissions]'), N'ticket_type', 'ColumnId'))
    ALTER TABLE [dbo].[event_submissions] ADD CONSTRAINT [DF__event_sub__ticke__5F9E293D] DEFAULT ('FREE_OPEN') FOR [ticket_type];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[event_submissions]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[event_submissions]'), N'status', 'ColumnId'))
    ALTER TABLE [dbo].[event_submissions] ADD CONSTRAINT [DF__event_sub__statu__60924D76] DEFAULT ('PENDING') FOR [status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[event_submissions]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[event_submissions]'), N'submitted_at', 'ColumnId'))
    ALTER TABLE [dbo].[event_submissions] ADD CONSTRAINT [DF__event_sub__submi__6462DE5A] DEFAULT (sysutcdatetime()) FOR [submitted_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[events]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[events]'), N'is_all_day', 'ColumnId'))
    ALTER TABLE [dbo].[events] ADD CONSTRAINT [DF__events__is_all_d__53385258] DEFAULT ((0)) FOR [is_all_day];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[events]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[events]'), N'ticket_type', 'ColumnId'))
    ALTER TABLE [dbo].[events] ADD CONSTRAINT [DF__events__ticket_t__55209ACA] DEFAULT ('FREE_OPEN') FOR [ticket_type];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[events]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[events]'), N'is_featured', 'ColumnId'))
    ALTER TABLE [dbo].[events] ADD CONSTRAINT [DF__events__is_featu__5614BF03] DEFAULT ((0)) FOR [is_featured];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[events]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[events]'), N'status', 'ColumnId'))
    ALTER TABLE [dbo].[events] ADD CONSTRAINT [DF__events__status__5708E33C] DEFAULT ('DRAFT') FOR [status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[events]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[events]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[events] ADD CONSTRAINT [DF__events__created___58F12BAE] DEFAULT (sysutcdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[events]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[events]'), N'updated_at', 'ColumnId'))
    ALTER TABLE [dbo].[events] ADD CONSTRAINT [DF__events__updated___59E54FE7] DEFAULT (sysutcdatetime()) FOR [updated_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[favorites]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[favorites]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[favorites] ADD CONSTRAINT [DF_favorites_created_at] DEFAULT (getdate()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itineraries]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[itineraries]'), N'num_people', 'ColumnId'))
    ALTER TABLE [dbo].[itineraries] ADD CONSTRAINT [DF__itinerari__num_p__245D67DE] DEFAULT ((1)) FOR [num_people];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itineraries]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[itineraries]'), N'include_stay', 'ColumnId'))
    ALTER TABLE [dbo].[itineraries] ADD CONSTRAINT [DF__itinerari__inclu__25518C17] DEFAULT ((1)) FOR [include_stay];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itineraries]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[itineraries]'), N'include_food', 'ColumnId'))
    ALTER TABLE [dbo].[itineraries] ADD CONSTRAINT [DF__itinerari__inclu__2645B050] DEFAULT ((1)) FOR [include_food];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itineraries]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[itineraries]'), N'include_attractions', 'ColumnId'))
    ALTER TABLE [dbo].[itineraries] ADD CONSTRAINT [DF__itinerari__inclu__2739D489] DEFAULT ((1)) FOR [include_attractions];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itineraries]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[itineraries]'), N'total_estimated_cost', 'ColumnId'))
    ALTER TABLE [dbo].[itineraries] ADD CONSTRAINT [DF__itinerari__total__282DF8C2] DEFAULT ((0)) FOR [total_estimated_cost];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itineraries]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[itineraries]'), N'status', 'ColumnId'))
    ALTER TABLE [dbo].[itineraries] ADD CONSTRAINT [DF__itinerari__statu__29221CFB] DEFAULT ('DRAFT') FOR [status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itineraries]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[itineraries]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[itineraries] ADD CONSTRAINT [DF__itinerari__creat__2A164134] DEFAULT (sysdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_alternatives]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[itinerary_alternatives]'), N'status', 'ColumnId'))
    ALTER TABLE [dbo].[itinerary_alternatives] ADD CONSTRAINT [DF__itinerary__statu__2B0A656D] DEFAULT ('SUGGESTED') FOR [status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_catalog_places]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[itinerary_catalog_places]'), N'is_active', 'ColumnId'))
    ALTER TABLE [dbo].[itinerary_catalog_places] ADD CONSTRAINT [DF__itinerary__is_ac__1FEDB87C] DEFAULT ((1)) FOR [is_active];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_catalog_places]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[itinerary_catalog_places]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[itinerary_catalog_places] ADD CONSTRAINT [DF__itinerary__creat__20E1DCB5] DEFAULT (sysutcdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_catalog_places]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[itinerary_catalog_places]'), N'price_basis', 'ColumnId'))
    ALTER TABLE [dbo].[itinerary_catalog_places] ADD CONSTRAINT [DF__itinerary__price__21D600EE] DEFAULT (N'PER_PERSON') FOR [price_basis];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_days]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[itinerary_days]'), N'day_cost', 'ColumnId'))
    ALTER TABLE [dbo].[itinerary_days] ADD CONSTRAINT [DF__itinerary__day_c__2BFE89A6] DEFAULT ((0)) FOR [day_cost];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_items]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[itinerary_items]'), N'quantity', 'ColumnId'))
    ALTER TABLE [dbo].[itinerary_items] ADD CONSTRAINT [DF__itinerary__quant__2CF2ADDF] DEFAULT ((1)) FOR [quantity];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_items]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[itinerary_items]'), N'unit_price', 'ColumnId'))
    ALTER TABLE [dbo].[itinerary_items] ADD CONSTRAINT [DF__itinerary__unit___2DE6D218] DEFAULT ((0)) FOR [unit_price];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_items]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[itinerary_items]'), N'estimated_cost', 'ColumnId'))
    ALTER TABLE [dbo].[itinerary_items] ADD CONSTRAINT [DF__itinerary__estim__2EDAF651] DEFAULT ((0)) FOR [estimated_cost];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_items]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[itinerary_items]'), N'travel_cost', 'ColumnId'))
    ALTER TABLE [dbo].[itinerary_items] ADD CONSTRAINT [DF__itinerary__trave__2FCF1A8A] DEFAULT ((0)) FOR [travel_cost];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[menu_items]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[menu_items]'), N'is_available', 'ColumnId'))
    ALTER TABLE [dbo].[menu_items] ADD CONSTRAINT [DF__menu_item__is_av__30C33EC3] DEFAULT ((1)) FOR [is_available];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_profiles]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[partner_profiles]'), N'approval_status', 'ColumnId'))
    ALTER TABLE [dbo].[partner_profiles] ADD CONSTRAINT [DF__partner_p__appro__31B762FC] DEFAULT ('PENDING') FOR [approval_status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_profiles]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[partner_profiles]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[partner_profiles] ADD CONSTRAINT [DF_partner_profiles_created_at] DEFAULT (sysutcdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_review_replies]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[partner_review_replies]'), N'updated_at', 'ColumnId'))
    ALTER TABLE [dbo].[partner_review_replies] ADD CONSTRAINT [DF__partner_r__updat__6F4A8121] DEFAULT (sysutcdatetime()) FOR [updated_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_subscriptions]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[partner_subscriptions]'), N'subscription_status', 'ColumnId'))
    ALTER TABLE [dbo].[partner_subscriptions] ADD CONSTRAINT [DF_partner_subscriptions_sub_status] DEFAULT ('PENDING') FOR [subscription_status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_subscriptions]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[partner_subscriptions]'), N'payment_status', 'ColumnId'))
    ALTER TABLE [dbo].[partner_subscriptions] ADD CONSTRAINT [DF_partner_subscriptions_pay_status] DEFAULT ('PENDING') FOR [payment_status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_subscriptions]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[partner_subscriptions]'), N'payment_method', 'ColumnId'))
    ALTER TABLE [dbo].[partner_subscriptions] ADD CONSTRAINT [DF_partner_subscriptions_pay_method] DEFAULT ('BANK_TRANSFER') FOR [payment_method];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_subscriptions]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[partner_subscriptions]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[partner_subscriptions] ADD CONSTRAINT [DF_partner_subscriptions_created_at] DEFAULT (sysutcdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_subscriptions]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[partner_subscriptions]'), N'is_renewal', 'ColumnId'))
    ALTER TABLE [dbo].[partner_subscriptions] ADD CONSTRAINT [DF_partner_subscriptions_is_renewal] DEFAULT ((0)) FOR [is_renewal];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[password_reset_tokens]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[password_reset_tokens]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[password_reset_tokens] ADD CONSTRAINT [DF_password_reset_tokens_created_at] DEFAULT (sysutcdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[payments]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[payments]'), N'status', 'ColumnId'))
    ALTER TABLE [dbo].[payments] ADD CONSTRAINT [DF__payments__status__32AB8735] DEFAULT ('PENDING') FOR [status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[payments]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[payments]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[payments] ADD CONSTRAINT [DF__payments__create__339FAB6E] DEFAULT (getdate()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[place_images]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[place_images]'), N'is_cover', 'ColumnId'))
    ALTER TABLE [dbo].[place_images] ADD CONSTRAINT [DF__place_ima__is_co__3493CFA7] DEFAULT ((0)) FOR [is_cover];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[place_lock_logs]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[place_lock_logs]'), N'locked_at', 'ColumnId'))
    ALTER TABLE [dbo].[place_lock_logs] ADD CONSTRAINT [df_pll_locked_at] DEFAULT (sysdatetime()) FOR [locked_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[places]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[places]'), N'avg_rating', 'ColumnId'))
    ALTER TABLE [dbo].[places] ADD CONSTRAINT [DF__places__avg_rati__3587F3E0] DEFAULT ((0)) FOR [avg_rating];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[places]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[places]'), N'review_count', 'ColumnId'))
    ALTER TABLE [dbo].[places] ADD CONSTRAINT [DF__places__review_c__367C1819] DEFAULT ((0)) FOR [review_count];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[places]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[places]'), N'view_count', 'ColumnId'))
    ALTER TABLE [dbo].[places] ADD CONSTRAINT [DF__places__view_cou__37703C52] DEFAULT ((0)) FOR [view_count];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[places]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[places]'), N'status', 'ColumnId'))
    ALTER TABLE [dbo].[places] ADD CONSTRAINT [DF__places__status__3864608B] DEFAULT ('ACTIVE') FOR [status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[places]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[places]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[places] ADD CONSTRAINT [DF__places__created___395884C4] DEFAULT (sysdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[public_catalog_change_log]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[public_catalog_change_log]'), N'changed_at', 'ColumnId'))
    ALTER TABLE [dbo].[public_catalog_change_log] ADD CONSTRAINT [DF__public_ca__chang__658C0CBD] DEFAULT (sysutcdatetime()) FOR [changed_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[public_place_provenance]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[public_place_provenance]'), N'updated_at', 'ColumnId'))
    ALTER TABLE [dbo].[public_place_provenance] ADD CONSTRAINT [DF__public_pl__updat__60C757A0] DEFAULT (sysutcdatetime()) FOR [updated_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[public_stay_details]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[public_stay_details]'), N'updated_at', 'ColumnId'))
    ALTER TABLE [dbo].[public_stay_details] ADD CONSTRAINT [DF__public_st__updat__74CE504D] DEFAULT (sysutcdatetime()) FOR [updated_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[refresh_tokens]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[refresh_tokens]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[refresh_tokens] ADD CONSTRAINT [DF_refresh_tokens_created_at] DEFAULT (sysutcdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[restaurants]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[restaurants]'), N'place_type', 'ColumnId'))
    ALTER TABLE [dbo].[restaurants] ADD CONSTRAINT [df_rest_type] DEFAULT ('RESTAURANT') FOR [place_type];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[reviews]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[reviews]'), N'status', 'ColumnId'))
    ALTER TABLE [dbo].[reviews] ADD CONSTRAINT [DF__reviews__status__3B40CD36] DEFAULT ('PENDING') FOR [status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[reviews]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[reviews]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[reviews] ADD CONSTRAINT [DF__reviews__created__3C34F16F] DEFAULT (sysdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[room_types]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[room_types]'), N'status', 'ColumnId'))
    ALTER TABLE [dbo].[room_types] ADD CONSTRAINT [DF__room_type__statu__3D2915A8] DEFAULT ('ACTIVE') FOR [status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[room_types]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[room_types]'), N'room_count', 'ColumnId'))
    ALTER TABLE [dbo].[room_types] ADD CONSTRAINT [df_room_count] DEFAULT ((1)) FOR [room_count];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[route_cache]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[route_cache]'), N'cached_at', 'ColumnId'))
    ALTER TABLE [dbo].[route_cache] ADD CONSTRAINT [DF__route_cac__cache__3E1D39E1] DEFAULT (sysdatetime()) FOR [cached_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[sepay_webhook_transactions]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[sepay_webhook_transactions]'), N'received_at', 'ColumnId'))
    ALTER TABLE [dbo].[sepay_webhook_transactions] ADD CONSTRAINT [DF_sepay_webhook_received_at] DEFAULT (sysutcdatetime()) FOR [received_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[subscription_packages]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[subscription_packages]'), N'is_active', 'ColumnId'))
    ALTER TABLE [dbo].[subscription_packages] ADD CONSTRAINT [DF_subscription_packages_is_active] DEFAULT ((1)) FOR [is_active];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[subscription_packages]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[subscription_packages]'), N'sort_order', 'ColumnId'))
    ALTER TABLE [dbo].[subscription_packages] ADD CONSTRAINT [DF_subscription_packages_sort_order] DEFAULT ((0)) FOR [sort_order];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[subscription_packages]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[subscription_packages]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[subscription_packages] ADD CONSTRAINT [DF_subscription_packages_created_at] DEFAULT (sysutcdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[subscription_status_logs]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[subscription_status_logs]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[subscription_status_logs] ADD CONSTRAINT [DF_sub_logs_created_at] DEFAULT (sysutcdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_appreciation_deliveries]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[survey_appreciation_deliveries]'), N'delivery_status', 'ColumnId'))
    ALTER TABLE [dbo].[survey_appreciation_deliveries] ADD CONSTRAINT [DF__survey_ap__deliv__420DC656] DEFAULT ('SENT') FOR [delivery_status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_appreciation_deliveries]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[survey_appreciation_deliveries]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[survey_appreciation_deliveries] ADD CONSTRAINT [DF__survey_ap__creat__4301EA8F] DEFAULT (sysutcdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_questions]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[survey_questions]'), N'is_required', 'ColumnId'))
    ALTER TABLE [dbo].[survey_questions] ADD CONSTRAINT [DF__survey_qu__is_re__3F115E1A] DEFAULT ((1)) FOR [is_required];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_questions]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[survey_questions]'), N'max_choices', 'ColumnId'))
    ALTER TABLE [dbo].[survey_questions] ADD CONSTRAINT [DF__survey_qu__max_c__4BCC3ABA] DEFAULT ((1)) FOR [max_choices];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_responses]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[survey_responses]'), N'status', 'ColumnId'))
    ALTER TABLE [dbo].[survey_responses] ADD CONSTRAINT [DF__survey_re__statu__40058253] DEFAULT ('SENT') FOR [status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_responses]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[survey_responses]'), N'sent_at', 'ColumnId'))
    ALTER TABLE [dbo].[survey_responses] ADD CONSTRAINT [DF__survey_re__sent___40F9A68C] DEFAULT (sysdatetime()) FOR [sent_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_responses]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[survey_responses]'), N'consent_agreed', 'ColumnId'))
    ALTER TABLE [dbo].[survey_responses] ADD CONSTRAINT [DF__survey_re__conse__4CC05EF3] DEFAULT ((0)) FOR [consent_agreed];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_trip_invitations]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[survey_trip_invitations]'), N'delivery_status', 'ColumnId'))
    ALTER TABLE [dbo].[survey_trip_invitations] ADD CONSTRAINT [DF__survey_tr__deliv__48BAC3E5] DEFAULT ('SENT') FOR [delivery_status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_trip_invitations]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[survey_trip_invitations]'), N'sent_at', 'ColumnId'))
    ALTER TABLE [dbo].[survey_trip_invitations] ADD CONSTRAINT [DF__survey_tr__sent___49AEE81E] DEFAULT (sysutcdatetime()) FOR [sent_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[surveys]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[surveys]'), N'target_role', 'ColumnId'))
    ALTER TABLE [dbo].[surveys] ADD CONSTRAINT [DF__surveys__target___41EDCAC5] DEFAULT ('ALL') FOR [target_role];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[surveys]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[surveys]'), N'status', 'ColumnId'))
    ALTER TABLE [dbo].[surveys] ADD CONSTRAINT [DF__surveys__status__42E1EEFE] DEFAULT ('DRAFT') FOR [status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[surveys]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[surveys]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[surveys] ADD CONSTRAINT [DF__surveys__created__43D61337] DEFAULT (sysdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[surveys]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[surveys]'), N'is_deleted', 'ColumnId'))
    ALTER TABLE [dbo].[surveys] ADD CONSTRAINT [DF__surveys__is_dele__4AD81681] DEFAULT ((0)) FOR [is_deleted];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[system_settings]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[system_settings]'), N'updated_at', 'ColumnId'))
    ALTER TABLE [dbo].[system_settings] ADD CONSTRAINT [DF__system_se__updat__44CA3770] DEFAULT (sysdatetime()) FOR [updated_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[transport_modes]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[transport_modes]'), N'cost_per_km', 'ColumnId'))
    ALTER TABLE [dbo].[transport_modes] ADD CONSTRAINT [DF__transport__cost___45BE5BA9] DEFAULT ((0)) FOR [cost_per_km];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[user_favorites]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[user_favorites]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[user_favorites] ADD CONSTRAINT [DF__user_favo__creat__46B27FE2] DEFAULT (sysdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[user_itinerary_preferences]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[user_itinerary_preferences]'), N'updated_at', 'ColumnId'))
    ALTER TABLE [dbo].[user_itinerary_preferences] ADD CONSTRAINT [DF__user_itin__updat__278EDA44] DEFAULT (sysutcdatetime()) FOR [updated_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[user_memberships]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[user_memberships]'), N'points', 'ColumnId'))
    ALTER TABLE [dbo].[user_memberships] ADD CONSTRAINT [DF__user_memb__point__47A6A41B] DEFAULT ((0)) FOR [points];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[user_memberships]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[user_memberships]'), N'joined_at', 'ColumnId'))
    ALTER TABLE [dbo].[user_memberships] ADD CONSTRAINT [DF__user_memb__joine__489AC854] DEFAULT (sysdatetime()) FOR [joined_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[users]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[users]'), N'status', 'ColumnId'))
    ALTER TABLE [dbo].[users] ADD CONSTRAINT [DF__users__status__498EEC8D] DEFAULT ('ACTIVE') FOR [status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[users]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[users]'), N'created_at', 'ColumnId'))
    ALTER TABLE [dbo].[users] ADD CONSTRAINT [DF__users__created_a__4A8310C6] DEFAULT (sysdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[users]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[users]'), N'email_verified', 'ColumnId'))
    ALTER TABLE [dbo].[users] ADD CONSTRAINT [DF_users_email_verified] DEFAULT ((0)) FOR [email_verified];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[users]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[users]'), N'failed_login_count', 'ColumnId'))
    ALTER TABLE [dbo].[users] ADD CONSTRAINT [DF_users_failed_login_count] DEFAULT ((0)) FOR [failed_login_count];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[users]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[users]'), N'admin_locked', 'ColumnId'))
    ALTER TABLE [dbo].[users] ADD CONSTRAINT [DF_users_admin_locked] DEFAULT ((0)) FOR [admin_locked];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[vip_offers]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[vip_offers]'), N'is_active', 'ColumnId'))
    ALTER TABLE [dbo].[vip_offers] ADD CONSTRAINT [DF__vip_offer__is_ac__4B7734FF] DEFAULT ((1)) FOR [is_active];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[vip_tiers]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[dbo].[vip_tiers]'), N'min_points', 'ColumnId'))
    ALTER TABLE [dbo].[vip_tiers] ADD CONSTRAINT [DF__vip_tiers__min_p__4C6B5938] DEFAULT ((0)) FOR [min_points];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itineraries]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[planner].[itineraries]'), N'status', 'ColumnId'))
    ALTER TABLE [planner].[itineraries] ADD CONSTRAINT [DF__itinerari__statu__0169315C] DEFAULT (N'DRAFT') FOR [status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itineraries]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[planner].[itineraries]'), N'notices_json', 'ColumnId'))
    ALTER TABLE [planner].[itineraries] ADD CONSTRAINT [DF__itinerari__notic__025D5595] DEFAULT (N'[]') FOR [notices_json];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itineraries]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[planner].[itineraries]'), N'recommendations_json', 'ColumnId'))
    ALTER TABLE [planner].[itineraries] ADD CONSTRAINT [DF__itinerari__recom__035179CE] DEFAULT (N'[]') FOR [recommendations_json];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itineraries]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[planner].[itineraries]'), N'created_at', 'ColumnId'))
    ALTER TABLE [planner].[itineraries] ADD CONSTRAINT [DF__itinerari__creat__04459E07] DEFAULT (sysutcdatetime()) FOR [created_at];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itinerary_budgets]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[planner].[itinerary_budgets]'), N'currency', 'ColumnId'))
    ALTER TABLE [planner].[itinerary_budgets] ADD CONSTRAINT [DF__itinerary__curre__1387E197] DEFAULT ('VND') FOR [currency];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itinerary_budgets]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[planner].[itinerary_budgets]'), N'entertainment_cost', 'ColumnId'))
    ALTER TABLE [planner].[itinerary_budgets] ADD CONSTRAINT [DF__itinerary__enter__147C05D0] DEFAULT ((0)) FOR [entertainment_cost];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itinerary_training_data]') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'[planner].[itinerary_training_data]'), N'created_at', 'ColumnId'))
    ALTER TABLE [planner].[itinerary_training_data] ADD CONSTRAINT [DF__itinerary__creat__1B29035F] DEFAULT (sysutcdatetime()) FOR [created_at];
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[attractions]') AND name = N'IX_attractions_category_price')
    CREATE NONCLUSTERED INDEX [IX_attractions_category_price] ON [dbo].[attractions] ([category_id] ASC, [ticket_price] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[chat_messages]') AND name = N'idx_cm_session')
    CREATE NONCLUSTERED INDEX [idx_cm_session] ON [dbo].[chat_messages] ([session_id] ASC, [created_at] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[email_verifications]') AND name = N'IX_email_verifications_user_id')
    CREATE NONCLUSTERED INDEX [IX_email_verifications_user_id] ON [dbo].[email_verifications] ([user_id] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[event_submissions]') AND name = N'IX_event_submissions_status_submitted_at')
    CREATE NONCLUSTERED INDEX [IX_event_submissions_status_submitted_at] ON [dbo].[event_submissions] ([status] ASC, [submitted_at] DESC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[events]') AND name = N'IX_events_status_start_time')
    CREATE NONCLUSTERED INDEX [IX_events_status_start_time] ON [dbo].[events] ([status] ASC, [is_featured] DESC, [start_time] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[favorites]') AND name = N'IX_favorites_user_id')
    CREATE NONCLUSTERED INDEX [IX_favorites_user_id] ON [dbo].[favorites] ([user_id] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[itineraries]') AND name = N'idx_itin_user_status')
    CREATE NONCLUSTERED INDEX [idx_itin_user_status] ON [dbo].[itineraries] ([user_id] ASC, [status] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[itinerary_items]') AND name = N'idx_item_day')
    CREATE NONCLUSTERED INDEX [idx_item_day] ON [dbo].[itinerary_items] ([day_id] ASC, [sort_order] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[menu_item_tastes]') AND name = N'IX_menu_item_tastes_taste_item')
    CREATE NONCLUSTERED INDEX [IX_menu_item_tastes_taste_item] ON [dbo].[menu_item_tastes] ([taste_id] ASC, [menu_item_id] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[menu_items]') AND name = N'idx_menu_place')
    CREATE NONCLUSTERED INDEX [idx_menu_place] ON [dbo].[menu_items] ([place_id] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[menu_items]') AND name = N'IX_menu_items_place_available')
    CREATE NONCLUSTERED INDEX [IX_menu_items_place_available] ON [dbo].[menu_items] ([place_id] ASC, [is_available] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[opening_hours]') AND name = N'IX_opening_hours_place_day')
    CREATE NONCLUSTERED INDEX [IX_opening_hours_place_day] ON [dbo].[opening_hours] ([place_id] ASC, [day_of_week] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[partner_profiles]') AND name = N'IX_partner_profiles_user_status')
    CREATE NONCLUSTERED INDEX [IX_partner_profiles_user_status] ON [dbo].[partner_profiles] ([user_id] ASC, [approval_status] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[partner_subscriptions]') AND name = N'IX_partner_subscriptions_created')
    CREATE NONCLUSTERED INDEX [IX_partner_subscriptions_created] ON [dbo].[partner_subscriptions] ([created_at] DESC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[partner_subscriptions]') AND name = N'IX_partner_subscriptions_partner')
    CREATE NONCLUSTERED INDEX [IX_partner_subscriptions_partner] ON [dbo].[partner_subscriptions] ([partner_id] ASC, [subscription_status] ASC, [end_date] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[partner_subscriptions]') AND name = N'IX_partner_subscriptions_revenue')
    CREATE NONCLUSTERED INDEX [IX_partner_subscriptions_revenue] ON [dbo].[partner_subscriptions] ([payment_status] ASC, [confirmed_at] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[password_reset_tokens]') AND name = N'IX_password_reset_tokens_user_active')
    CREATE NONCLUSTERED INDEX [IX_password_reset_tokens_user_active] ON [dbo].[password_reset_tokens] ([user_id] ASC, [expires_at] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[place_images]') AND name = N'idx_img_place')
    CREATE NONCLUSTERED INDEX [idx_img_place] ON [dbo].[place_images] ([place_id] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[place_images]') AND name = N'IX_place_images_place_cover')
    CREATE NONCLUSTERED INDEX [IX_place_images_place_cover] ON [dbo].[place_images] ([place_id] ASC, [is_cover] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[place_lock_logs]') AND name = N'idx_pll_place_open')
    CREATE NONCLUSTERED INDEX [idx_pll_place_open] ON [dbo].[place_lock_logs] ([place_id] ASC, [unlocked_at] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[places]') AND name = N'idx_places_name')
    CREATE NONCLUSTERED INDEX [idx_places_name] ON [dbo].[places] ([name] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[places]') AND name = N'idx_places_partner')
    CREATE NONCLUSTERED INDEX [idx_places_partner] ON [dbo].[places] ([partner_id] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[places]') AND name = N'idx_places_type_status_district')
    CREATE NONCLUSTERED INDEX [idx_places_type_status_district] ON [dbo].[places] ([place_type] ASC, [status] ASC, [district_id] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[places]') AND name = N'IX_places_admin_status_created')
    CREATE NONCLUSTERED INDEX [IX_places_admin_status_created] ON [dbo].[places] ([status] ASC, [created_at] DESC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[places]') AND name = N'IX_places_filter_covering')
    CREATE NONCLUSTERED INDEX [IX_places_filter_covering] ON [dbo].[places] ([status] ASC, [district_id] ASC, [avg_rating] DESC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[places]') AND name = N'IX_places_partner_dashboard')
    CREATE NONCLUSTERED INDEX [IX_places_partner_dashboard] ON [dbo].[places] ([partner_id] ASC, [status] ASC, [created_at] DESC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[places]') AND name = N'IX_places_type_status_rating')
    CREATE NONCLUSTERED INDEX [IX_places_type_status_rating] ON [dbo].[places] ([place_type] ASC, [status] ASC, [avg_rating] DESC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[places]') AND name = N'UQ_public_reference_key')
    CREATE UNIQUE NONCLUSTERED INDEX [UQ_public_reference_key] ON [dbo].[places] ([reference_key] ASC) WHERE ([reference_key] IS NOT NULL);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[refresh_tokens]') AND name = N'IX_refresh_tokens_user_active')
    CREATE NONCLUSTERED INDEX [IX_refresh_tokens_user_active] ON [dbo].[refresh_tokens] ([user_id] ASC, [expires_at] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[restaurants]') AND name = N'IX_restaurants_cuisine_price')
    CREATE NONCLUSTERED INDEX [IX_restaurants_cuisine_price] ON [dbo].[restaurants] ([cuisine_id] ASC, [price_min] ASC, [price_max] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[restaurants]') AND name = N'IX_restaurants_price_range')
    CREATE NONCLUSTERED INDEX [IX_restaurants_price_range] ON [dbo].[restaurants] ([price_min] ASC, [price_max] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[reviews]') AND name = N'idx_rev_place_status')
    CREATE NONCLUSTERED INDEX [idx_rev_place_status] ON [dbo].[reviews] ([place_id] ASC, [status] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[room_types]') AND name = N'idx_room_place')
    CREATE NONCLUSTERED INDEX [idx_room_place] ON [dbo].[room_types] ([place_id] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[room_types]') AND name = N'idx_room_place_status_price')
    CREATE NONCLUSTERED INDEX [idx_room_place_status_price] ON [dbo].[room_types] ([place_id] ASC, [status] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[sepay_webhook_transactions]') AND name = N'IX_sepay_webhook_transactions_code')
    CREATE NONCLUSTERED INDEX [IX_sepay_webhook_transactions_code] ON [dbo].[sepay_webhook_transactions] ([transaction_code] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[sepay_webhook_transactions]') AND name = N'IX_sepay_webhook_transactions_status_received')
    CREATE NONCLUSTERED INDEX [IX_sepay_webhook_transactions_status_received] ON [dbo].[sepay_webhook_transactions] ([processing_status] ASC, [received_at] DESC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[survey_appreciation_deliveries]') AND name = N'IX_survey_appreciation_email_hash')
    CREATE NONCLUSTERED INDEX [IX_survey_appreciation_email_hash] ON [dbo].[survey_appreciation_deliveries] ([email_hash] ASC, [created_at] DESC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[survey_questions]') AND name = N'UQ_question_code')
    CREATE UNIQUE NONCLUSTERED INDEX [UQ_question_code] ON [dbo].[survey_questions] ([survey_id] ASC, [question_code] ASC) WHERE ([question_code] IS NOT NULL);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[survey_responses]') AND name = N'idx_sr_survey')
    CREATE NONCLUSTERED INDEX [idx_sr_survey] ON [dbo].[survey_responses] ([survey_id] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[survey_responses]') AND name = N'idx_sr_user')
    CREATE NONCLUSTERED INDEX [idx_sr_user] ON [dbo].[survey_responses] ([user_id] ASC, [status] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[survey_responses]') AND name = N'UQ_survey_request')
    CREATE UNIQUE NONCLUSTERED INDEX [UQ_survey_request] ON [dbo].[survey_responses] ([request_id] ASC) WHERE ([request_id] IS NOT NULL);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[surveys]') AND name = N'UQ_survey_code')
    CREATE UNIQUE NONCLUSTERED INDEX [UQ_survey_code] ON [dbo].[surveys] ([survey_code] ASC) WHERE ([survey_code] IS NOT NULL);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[user_favorites]') AND name = N'idx_fav_place')
    CREATE NONCLUSTERED INDEX [idx_fav_place] ON [dbo].[user_favorites] ([place_id] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[users]') AND name = N'UX_users_phone')
    CREATE UNIQUE NONCLUSTERED INDEX [UX_users_phone] ON [dbo].[users] ([phone] ASC) WHERE ([phone] IS NOT NULL);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[users]') AND name = N'UX_users_public_id')
    CREATE UNIQUE NONCLUSTERED INDEX [UX_users_public_id] ON [dbo].[users] ([public_id] ASC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'[planner].[itineraries]') AND name = N'IX_planner_owner_created')
    CREATE NONCLUSTERED INDEX [IX_planner_owner_created] ON [planner].[itineraries] ([user_id] ASC, [created_at] DESC, [id] DESC);
GO

-- =====================================================================
-- DỮ LIỆU ĐẦY ĐỦ (SEED DATA CHO TOÀN BỘ BẢNG TRONG DANANGGO)
-- =====================================================================

/****** Data for Table [dbo].[roles] (3 rows) ******/
SET IDENTITY_INSERT [dbo].[roles] ON;
GO
INSERT INTO [dbo].[roles] ([role_id], [role_name]) VALUES (1, 'User');
INSERT INTO [dbo].[roles] ([role_id], [role_name]) VALUES (2, 'Partner');
INSERT INTO [dbo].[roles] ([role_id], [role_name]) VALUES (3, 'Admin');
GO
SET IDENTITY_INSERT [dbo].[roles] OFF;
GO

/****** Data for Table [dbo].[districts] (8 rows) ******/
SET IDENTITY_INSERT [dbo].[districts] ON;
GO
INSERT INTO [dbo].[districts] ([district_id], [name]) VALUES (1, N'Hải Châu');
INSERT INTO [dbo].[districts] ([district_id], [name]) VALUES (2, N'Thanh Khê');
INSERT INTO [dbo].[districts] ([district_id], [name]) VALUES (3, N'Sơn Trà');
INSERT INTO [dbo].[districts] ([district_id], [name]) VALUES (4, N'Ngũ Hành Sơn');
INSERT INTO [dbo].[districts] ([district_id], [name]) VALUES (5, N'Liên Chiểu');
INSERT INTO [dbo].[districts] ([district_id], [name]) VALUES (6, N'Cẩm Lệ');
INSERT INTO [dbo].[districts] ([district_id], [name]) VALUES (7, N'Hòa Vang');
INSERT INTO [dbo].[districts] ([district_id], [name]) VALUES (8, N'Hoàng Sa');
GO
SET IDENTITY_INSERT [dbo].[districts] OFF;
GO

/****** Data for Table [dbo].[cuisines] (10 rows) ******/
SET IDENTITY_INSERT [dbo].[cuisines] ON;
GO
INSERT INTO [dbo].[cuisines] ([cuisine_id], [name]) VALUES (1, N'Hải sản');
INSERT INTO [dbo].[cuisines] ([cuisine_id], [name]) VALUES (2, N'Bánh xèo');
INSERT INTO [dbo].[cuisines] ([cuisine_id], [name]) VALUES (3, N'Lẩu cá');
INSERT INTO [dbo].[cuisines] ([cuisine_id], [name]) VALUES (4, N'Cao lầu');
INSERT INTO [dbo].[cuisines] ([cuisine_id], [name]) VALUES (5, N'Mì Quảng');
INSERT INTO [dbo].[cuisines] ([cuisine_id], [name]) VALUES (6, N'Bún chả cá');
INSERT INTO [dbo].[cuisines] ([cuisine_id], [name]) VALUES (7, N'Bánh canh');
INSERT INTO [dbo].[cuisines] ([cuisine_id], [name]) VALUES (8, N'Cơm nhà');
INSERT INTO [dbo].[cuisines] ([cuisine_id], [name]) VALUES (9, N'Ăn vặt & Chè');
INSERT INTO [dbo].[cuisines] ([cuisine_id], [name]) VALUES (10, N'Cà phê');
GO
SET IDENTITY_INSERT [dbo].[cuisines] OFF;
GO

/****** Data for Table [dbo].[tastes] (6 rows) ******/
SET IDENTITY_INSERT [dbo].[tastes] ON;
GO
INSERT INTO [dbo].[tastes] ([taste_id], [name]) VALUES (1, N'Cay');
INSERT INTO [dbo].[tastes] ([taste_id], [name]) VALUES (2, N'Ngọt');
INSERT INTO [dbo].[tastes] ([taste_id], [name]) VALUES (3, N'Chua');
INSERT INTO [dbo].[tastes] ([taste_id], [name]) VALUES (4, N'Mặn');
INSERT INTO [dbo].[tastes] ([taste_id], [name]) VALUES (5, N'Thanh đạm');
INSERT INTO [dbo].[tastes] ([taste_id], [name]) VALUES (6, N'Béo');
GO
SET IDENTITY_INSERT [dbo].[tastes] OFF;
GO

/****** Data for Table [dbo].[attraction_categories] (5 rows) ******/
SET IDENTITY_INSERT [dbo].[attraction_categories] ON;
GO
INSERT INTO [dbo].[attraction_categories] ([category_id], [name]) VALUES (1, N'Bãi biển');
INSERT INTO [dbo].[attraction_categories] ([category_id], [name]) VALUES (2, N'Núi / Thiên nhiên');
INSERT INTO [dbo].[attraction_categories] ([category_id], [name]) VALUES (3, N'Văn hóa / Lịch sử');
INSERT INTO [dbo].[attraction_categories] ([category_id], [name]) VALUES (4, N'Giải trí');
INSERT INTO [dbo].[attraction_categories] ([category_id], [name]) VALUES (5, N'Chùa / Tâm linh');
GO
SET IDENTITY_INSERT [dbo].[attraction_categories] OFF;
GO

/****** Data for Table [dbo].[amenities] (7 rows) ******/
SET IDENTITY_INSERT [dbo].[amenities] ON;
GO
INSERT INTO [dbo].[amenities] ([amenity_id], [name], [icon]) VALUES (1, N'Wi-Fi miễn phí', NULL);
INSERT INTO [dbo].[amenities] ([amenity_id], [name], [icon]) VALUES (2, N'Hồ bơi', NULL);
INSERT INTO [dbo].[amenities] ([amenity_id], [name], [icon]) VALUES (3, N'Bữa sáng', NULL);
INSERT INTO [dbo].[amenities] ([amenity_id], [name], [icon]) VALUES (4, N'Điều hòa', NULL);
INSERT INTO [dbo].[amenities] ([amenity_id], [name], [icon]) VALUES (5, N'Đưa đón sân bay', NULL);
INSERT INTO [dbo].[amenities] ([amenity_id], [name], [icon]) VALUES (6, N'Chỗ đậu xe', NULL);
INSERT INTO [dbo].[amenities] ([amenity_id], [name], [icon]) VALUES (7, N'Gần biển', NULL);
GO
SET IDENTITY_INSERT [dbo].[amenities] OFF;
GO

/****** Data for Table [dbo].[transport_modes] (5 rows) ******/
SET IDENTITY_INSERT [dbo].[transport_modes] ON;
GO
INSERT INTO [dbo].[transport_modes] ([mode_id], [code], [name], [cost_per_km]) VALUES (1, 'WALK', N'Đi bộ', 0);
INSERT INTO [dbo].[transport_modes] ([mode_id], [code], [name], [cost_per_km]) VALUES (2, 'MOTORBIKE', N'Xe máy', 3000);
INSERT INTO [dbo].[transport_modes] ([mode_id], [code], [name], [cost_per_km]) VALUES (3, 'CAR', N'Ô tô', 12000);
INSERT INTO [dbo].[transport_modes] ([mode_id], [code], [name], [cost_per_km]) VALUES (4, 'TAXI', N'Taxi', 15000);
INSERT INTO [dbo].[transport_modes] ([mode_id], [code], [name], [cost_per_km]) VALUES (5, 'BUS', N'Xe buýt', 0);
GO
SET IDENTITY_INSERT [dbo].[transport_modes] OFF;
GO

/****** Data for Table [dbo].[subscription_packages] (3 rows) ******/
SET IDENTITY_INSERT [dbo].[subscription_packages] ON;
GO
INSERT INTO [dbo].[subscription_packages] ([package_id], [package_code], [name], [duration_months], [price], [description], [is_active], [sort_order], [created_at], [updated_at]) VALUES (1, '1_MONTH', N'Gói 1 tháng', 1, 500000, N'Dành cho đối tác trải nghiệm dịch vụ nền tảng DaNangGo trong 1 tháng.', 1, 1, '2026-10-23 04:24:45.335', NULL);
INSERT INTO [dbo].[subscription_packages] ([package_id], [package_code], [name], [duration_months], [price], [description], [is_active], [sort_order], [created_at], [updated_at]) VALUES (2, '6_MONTHS', N'Gói 6 tháng', 6, 2500000, N'Gói nửa năm tiết kiệm chi phí, tối ưu tiếp cận du khách tại Đà Nẵng.', 1, 2, '2026-10-23 04:24:45.341', NULL);
INSERT INTO [dbo].[subscription_packages] ([package_id], [package_code], [name], [duration_months], [price], [description], [is_active], [sort_order], [created_at], [updated_at]) VALUES (3, '1_YEAR', N'Gói 1 năm', 12, 4500000, N'Gói cả năm ưu đãi cao nhất, duy trì dịch vụ liên tục và ổn định.', 1, 3, '2026-10-23 04:24:45.341', NULL);
GO
SET IDENTITY_INSERT [dbo].[subscription_packages] OFF;
GO

/****** Data for Table [dbo].[users] (31 rows) ******/
SET IDENTITY_INSERT [dbo].[users] ON;
GO
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (1, 3, N'Quản Trị Viên', 'admin@dananggo.vn', '$2b$12$KDXXJyM607ncMkVWNRvHF.gkaknfLLF76IfjA.V909bFkxDOpH3aO', NULL, NULL, NULL, 'ACTIVE', '2026-10-14 03:59:00.922', NULL, N'AD-26-WPK4VB7B', 1, 0, NULL, '2026-11-09 13:08:09.267', 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (5, 1, N'trần văn an', 'tranvantu10@dtu.edu.vn', '$2b$12$gOXCVXbFTHbJr1gvN8mM9uUgUQ4MRGhJCCKetZRoSmv/7J4woUoj2', NULL, NULL, NULL, 'ACTIVE', '2026-10-15 02:48:48.789', NULL, N'KH-26-VTEFQKMK', 1, 2, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (30, 1, N'phạm văn nhật', 'nhat280605@gmail.com', '$2b$12$qbZI9HYBhkT0lvHID911fO85e59q3NU9Sx3oFebz6p3gDOO6XCObG', NULL, NULL, NULL, 'ACTIVE', '2026-10-17 02:24:01.198', NULL, N'KH-26-ZAUC2M2Q', 0, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (177, 2, N'Đối Tác Mẫu DanangGo', 'partner@dananggo.vn', '$2b$12$sBsx/IAsnlA7HlC4z3jSSOYDQMZ.xIHged5.MVPXscJD40xsUPIj6', NULL, NULL, NULL, 'ACTIVE', '2026-10-21 06:07:29.116', NULL, N'PT-DEMO-01', 1, 0, NULL, '2026-10-23 02:26:50.013', 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (299, 1, N'Trần văn tú', 'vantutran218@gmail.com', '$2b$12$MCjjEsvdSm/NGqlxJDonj.ljfN8Zwgb.xhZCXtYvIS5PcOEmnh2vi', NULL, NULL, NULL, 'ACTIVE', '2026-10-22 11:55:43.476', NULL, N'KH-26-B4H2UFHK', 1, 0, NULL, '2026-12-01 12:11:02.574', 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (340, 2, N'Đối Tác Mẫu DanangGo', 'doitac@dananggo.vn', '$2b$12$jb9/qnM99yNGkY0BrEBmwu.hTCame8AdNjOAAzvKmN9gX0Oi3XiU6', '0905123456', NULL, NULL, 'ACTIVE', '2026-11-09 11:31:23.880', NULL, N'NCC-2026-DOITAC01', 1, 0, NULL, '2026-11-09 13:09:19.417', 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (341, 1, N'[Mẫu Ranking] Khách 1', 'reviewer01@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.191', NULL, N'KH-26-XBL4YDCC', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (342, 1, N'[Mẫu Ranking] Khách 2', 'reviewer02@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.195', NULL, N'KH-26-DE8VCSQD', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (343, 1, N'[Mẫu Ranking] Khách 3', 'reviewer03@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.201', NULL, N'KH-26-55A3TXUZ', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (344, 1, N'[Mẫu Ranking] Khách 4', 'reviewer04@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.201', NULL, N'KH-26-NFZTM57C', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (345, 1, N'[Mẫu Ranking] Khách 5', 'reviewer05@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.201', NULL, N'KH-26-VEFLTCFF', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (346, 1, N'[Mẫu Ranking] Khách 6', 'reviewer06@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.201', NULL, N'KH-26-MW7FJDTT', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (347, 1, N'[Mẫu Ranking] Khách 7', 'reviewer07@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.201', NULL, N'KH-26-EMQ2ZK6J', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (348, 1, N'[Mẫu Ranking] Khách 8', 'reviewer08@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.201', NULL, N'KH-26-4MD7YBBD', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (349, 1, N'[Mẫu Ranking] Khách 9', 'reviewer09@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.201', NULL, N'KH-26-3JRYUG4J', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (350, 1, N'[Mẫu Ranking] Khách 10', 'reviewer10@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.205', NULL, N'KH-26-93LM8JEF', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (351, 2, N'[Mẫu Ranking] Đối tác 01', 'stay01@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.205', NULL, N'NCC-26-4U7N5VA5', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (352, 2, N'[Mẫu Ranking] Đối tác 02', 'stay02@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.294', NULL, N'NCC-26-VF6ALVL2', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (353, 2, N'[Mẫu Ranking] Đối tác 03', 'stay03@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.298', NULL, N'NCC-26-6J29WAUA', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (354, 2, N'[Mẫu Ranking] Đối tác 04', 'stay04@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.308', NULL, N'NCC-26-4RFJNGGT', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (355, 2, N'[Mẫu Ranking] Đối tác 05', 'stay05@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.318', NULL, N'NCC-26-LE4YJDTE', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (356, 2, N'[Mẫu Ranking] Đối tác 06', 'stay06@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.333', NULL, N'NCC-26-528SLPUB', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (357, 2, N'[Mẫu Ranking] Đối tác 07', 'stay07@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.338', NULL, N'NCC-26-5QPLG6VY', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (358, 2, N'[Mẫu Ranking] Đối tác 08', 'stay08@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.344', NULL, N'NCC-26-ELU8YR9G', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (359, 2, N'[Mẫu Ranking] Đối tác 09', 'stay09@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.348', NULL, N'NCC-26-MDEKQVNM', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (360, 2, N'[Mẫu Ranking] Đối tác 10', 'stay10@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.353', NULL, N'NCC-26-7X7HWQLF', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (361, 2, N'[Mẫu Ranking] Đối tác 11', 'stay11@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.363', NULL, N'NCC-26-X2TF4AKX', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (362, 2, N'[Mẫu Ranking] Đối tác 12', 'stay12@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.368', NULL, N'NCC-26-SG63N8Z5', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (363, 2, N'[Mẫu Ranking] Đối tác 13', 'stay13@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.373', NULL, N'NCC-26-8AJSPXSM', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (364, 2, N'[Mẫu Ranking] Đối tác 14', 'stay14@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.378', NULL, N'NCC-26-LTATTQY5', 1, 0, NULL, NULL, 0);
INSERT INTO [dbo].[users] ([user_id], [role_id], [full_name], [email], [password_hash], [phone], [date_of_birth], [avatar_url], [status], [created_at], [updated_at], [public_id], [email_verified], [failed_login_count], [locked_until], [last_login_at], [admin_locked]) VALUES (365, 2, N'[Mẫu Ranking] Đối tác 15', 'stay15@ranking.dananggo.test', '$2b$12$CbbisVei3u9h2Xu9aWd1YesVGR2vuizHPN8qB53zrHkya7/llQ4sa', NULL, NULL, NULL, 'ACTIVE', '2026-11-13 00:54:46.383', NULL, N'NCC-26-6USZDQX4', 1, 0, NULL, NULL, 0);
GO
SET IDENTITY_INSERT [dbo].[users] OFF;
GO

/****** Data for Table [dbo].[partner_profiles] (17 rows) ******/
SET IDENTITY_INSERT [dbo].[partner_profiles] ON;
GO
INSERT INTO [dbo].[partner_profiles] ([partner_id], [user_id], [business_name], [contact_phone], [address], [approval_status], [approved_by], [approved_at], [service_type], [tax_code], [created_at], [rejection_reason]) VALUES (87, 177, N'Nhà Hàng Biển Mỹ Khê & Bánh Xèo Bà Ba', '0905999888', N'Lô 14 Võ Nguyên Giáp, Sơn Trà', 'APPROVED', NULL, '2026-10-21 06:07:29.130', N'TABLE', NULL, '2026-10-21 06:07:29.130', NULL);
INSERT INTO [dbo].[partner_profiles] ([partner_id], [user_id], [business_name], [contact_phone], [address], [approval_status], [approved_by], [approved_at], [service_type], [tax_code], [created_at], [rejection_reason]) VALUES (166, 340, N'Hộ Kinh Doanh Mì Hoành Thánh Tàu Bay', '0905123456', N'215 Đường Trần Cao Vân, Xuân Hà, Thanh Khê, Đà Nẵng', 'APPROVED', NULL, '2026-11-09 11:31:23.896', N'TABLE', '0401826459', '2026-11-09 11:31:23.896', NULL);
INSERT INTO [dbo].[partner_profiles] ([partner_id], [user_id], [business_name], [contact_phone], [address], [approval_status], [approved_by], [approved_at], [service_type], [tax_code], [created_at], [rejection_reason]) VALUES (167, 351, N'Furama Resort Danang', NULL, N'103–105 Võ Nguyên Giáp, Ngũ Hành Sơn, Đà Nẵng', 'APPROVED', 1, '2026-11-13 00:54:46.210', N'STAY', NULL, '2026-11-13 00:54:46.210', NULL);
INSERT INTO [dbo].[partner_profiles] ([partner_id], [user_id], [business_name], [contact_phone], [address], [approval_status], [approved_by], [approved_at], [service_type], [tax_code], [created_at], [rejection_reason]) VALUES (168, 352, N'Naman Retreat', NULL, N'Đường Trường Sa, Ngũ Hành Sơn, Đà Nẵng', 'APPROVED', 1, '2026-11-13 00:54:46.294', N'STAY', NULL, '2026-11-13 00:54:46.294', NULL);
INSERT INTO [dbo].[partner_profiles] ([partner_id], [user_id], [business_name], [contact_phone], [address], [approval_status], [approved_by], [approved_at], [service_type], [tax_code], [created_at], [rejection_reason]) VALUES (169, 353, N'TIA Wellness Resort', NULL, N'109 Võ Nguyên Giáp, Ngũ Hành Sơn, Đà Nẵng', 'APPROVED', 1, '2026-11-13 00:54:46.298', N'STAY', NULL, '2026-11-13 00:54:46.298', NULL);
INSERT INTO [dbo].[partner_profiles] ([partner_id], [user_id], [business_name], [contact_phone], [address], [approval_status], [approved_by], [approved_at], [service_type], [tax_code], [created_at], [rejection_reason]) VALUES (170, 354, N'Rom Casa Hostel', NULL, N'47 An Thượng 4, Mỹ An, Ngũ Hành Sơn, Đà Nẵng', 'APPROVED', 1, '2026-11-13 00:54:46.308', N'STAY', NULL, '2026-11-13 00:54:46.308', NULL);
INSERT INTO [dbo].[partner_profiles] ([partner_id], [user_id], [business_name], [contact_phone], [address], [approval_status], [approved_by], [approved_at], [service_type], [tax_code], [created_at], [rejection_reason]) VALUES (171, 355, N'Scala Hostel', NULL, N'102 Hồ Nghinh, An Hải, Đà Nẵng', 'APPROVED', 1, '2026-11-13 00:54:46.318', N'STAY', NULL, '2026-11-13 00:54:46.318', NULL);
INSERT INTO [dbo].[partner_profiles] ([partner_id], [user_id], [business_name], [contact_phone], [address], [approval_status], [approved_by], [approved_at], [service_type], [tax_code], [created_at], [rejection_reason]) VALUES (172, 356, N'The Backpacker Hostel & Spa', NULL, N'27 Nguyễn Đình, An Hải, Đà Nẵng', 'APPROVED', 1, '2026-11-13 00:54:46.333', N'STAY', NULL, '2026-11-13 00:54:46.333', NULL);
INSERT INTO [dbo].[partner_profiles] ([partner_id], [user_id], [business_name], [contact_phone], [address], [approval_status], [approved_by], [approved_at], [service_type], [tax_code], [created_at], [rejection_reason]) VALUES (173, 357, N'Mộc House Homestay', NULL, N'K39 H02/06 Võ Văn Kiệt, Sơn Trà, Đà Nẵng', 'APPROVED', 1, '2026-11-13 00:54:46.338', N'STAY', NULL, '2026-11-13 00:54:46.338', NULL);
INSERT INTO [dbo].[partner_profiles] ([partner_id], [user_id], [business_name], [contact_phone], [address], [approval_status], [approved_by], [approved_at], [service_type], [tax_code], [created_at], [rejection_reason]) VALUES (174, 358, N'Banana Flower Homestay', NULL, N'85 Nguyễn Du, Thạch Thang, Hải Châu, Đà Nẵng', 'APPROVED', 1, '2026-11-13 00:54:46.344', N'STAY', NULL, '2026-11-13 00:54:46.344', NULL);
INSERT INTO [dbo].[partner_profiles] ([partner_id], [user_id], [business_name], [contact_phone], [address], [approval_status], [approved_by], [approved_at], [service_type], [tax_code], [created_at], [rejection_reason]) VALUES (175, 359, N'Little Flower Homestay', NULL, N'72 Hoàng Đức Lương, An Hải Bắc, Sơn Trà, Đà Nẵng', 'APPROVED', 1, '2026-11-13 00:54:46.348', N'STAY', NULL, '2026-11-13 00:54:46.348', NULL);
INSERT INTO [dbo].[partner_profiles] ([partner_id], [user_id], [business_name], [contact_phone], [address], [approval_status], [approved_by], [approved_at], [service_type], [tax_code], [created_at], [rejection_reason]) VALUES (176, 360, N'Dolphin Hotel and Apartment', NULL, N'09 Tân Thuận, Mân Thái, Sơn Trà, Đà Nẵng', 'APPROVED', 1, '2026-11-13 00:54:46.353', N'STAY', NULL, '2026-11-13 00:54:46.353', NULL);
INSERT INTO [dbo].[partner_profiles] ([partner_id], [user_id], [business_name], [contact_phone], [address], [approval_status], [approved_by], [approved_at], [service_type], [tax_code], [created_at], [rejection_reason]) VALUES (177, 361, N'Sanayen Villa & Residences', NULL, N'15 Đỗ Thế Chấp, Phước Mỹ, Sơn Trà, Đà Nẵng', 'APPROVED', 1, '2026-11-13 00:54:46.363', N'STAY', NULL, '2026-11-13 00:54:46.363', NULL);
INSERT INTO [dbo].[partner_profiles] ([partner_id], [user_id], [business_name], [contact_phone], [address], [approval_status], [approved_by], [approved_at], [service_type], [tax_code], [created_at], [rejection_reason]) VALUES (178, 362, N'Lantana House Boutique Da Nang', NULL, N'02 Mỹ Khê 1, Phước Mỹ, Sơn Trà, Đà Nẵng', 'APPROVED', 1, '2026-11-13 00:54:46.368', N'STAY', NULL, '2026-11-13 00:54:46.368', NULL);
INSERT INTO [dbo].[partner_profiles] ([partner_id], [user_id], [business_name], [contact_phone], [address], [approval_status], [approved_by], [approved_at], [service_type], [tax_code], [created_at], [rejection_reason]) VALUES (179, 363, N'Sala Danang Beach Hotel', NULL, N'36–38 Lâm Hoành, An Hải, Đà Nẵng', 'APPROVED', 1, '2026-11-13 00:54:46.373', N'STAY', NULL, '2026-11-13 00:54:46.373', NULL);
INSERT INTO [dbo].[partner_profiles] ([partner_id], [user_id], [business_name], [contact_phone], [address], [approval_status], [approved_by], [approved_at], [service_type], [tax_code], [created_at], [rejection_reason]) VALUES (180, 364, N'HAIAN Beach Hotel & Spa', NULL, N'278 Võ Nguyên Giáp, Đà Nẵng', 'APPROVED', 1, '2026-11-13 00:54:46.378', N'STAY', NULL, '2026-11-13 00:54:46.378', NULL);
INSERT INTO [dbo].[partner_profiles] ([partner_id], [user_id], [business_name], [contact_phone], [address], [approval_status], [approved_by], [approved_at], [service_type], [tax_code], [created_at], [rejection_reason]) VALUES (181, 365, N'Monarque Hotel Danang', NULL, N'238 Võ Nguyên Giáp, An Hải, Đà Nẵng', 'APPROVED', 1, '2026-11-13 00:54:46.383', N'STAY', NULL, '2026-11-13 00:54:46.383', NULL);
GO
SET IDENTITY_INSERT [dbo].[partner_profiles] OFF;
GO

/****** Data for Table [dbo].[places] (69 rows) ******/
SET IDENTITY_INSERT [dbo].[places] ON;
GO
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (1, 'RESTAURANT', N'Hải Sản Tươi Sống Mỹ Khê', N'Nhà hàng hải sản uy tín bậc nhất ven biển Mỹ Khê, hải sản tươi sống bắt trực tiếp từ hồ kính, chế biến theo phong vị miền Trung đậm đà.', N'280 Đường Võ Nguyên Giáp, Phước Mỹ', 4, 16.0594, 108.2443, '02363999888', 'https://haisanmykhe.dananggo.vn', 87, 0, 0, 3200, N'Hải sản tươi sống', 'ACTIVE', NULL, '2026-10-08 02:50:51.046', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/hai-san-my-khe', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (2, 'RESTAURANT', N'Bánh Xèo Bà Ba', N'Bánh xèo miền Trung giòn rụm tráng chảo gang truyền thống, nhân tôm đất tươi và thịt ba chỉ, ăn kèm rau sống Trà Quế và nước tương đậu phộng béo bùi.', N'124 Đường Trưng Nữ Vương, Bình Hiên', 1, 16.0544, 108.2201, '02363811223', 'https://banhxeobaba.dananggo.vn', 87, 0, 0, 1451, N'Bánh xèo giòn rụm', 'ACTIVE', NULL, '2026-10-08 02:50:51.046', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/banh-xeo-ba-ba', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (3, 'RESTAURANT', N'Cao Lầu Hội An Giao Lưu', N'Cao lầu chuẩn phong cách Hội An ngay giữa lòng Đà Nẵng, sợi mì tro củi tràm dai giòn ăn cùng thịt xá xíu rim ngũ vị và tóp mỡ giòn tan.', N'88 Đường Phạm Văn Đồng, An Hải Bắc', 3, 16.0711, 108.2381, '02363932345', 'https://caolaugiaoluu.dananggo.vn', 87, 0, 0, 1681, N'Chuẩn vị Phố Hội', 'ACTIVE', NULL, '2026-10-08 02:50:51.046', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/cao-lau-hoi-an-giao-luu', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (4, 'RESTAURANT', N'Mì Hoành Thánh Tàu Bay', N'Quán mì gia truyền phong cách Hoa - Quảng tồn tại hơn 50 năm tại Đà Nẵng, sợi mì trứng tươi làm thủ công mỗi ngày.', N'215 Đường Trần Cao Vân, Xuân Hà', 2, 16.0678, 108.1923, '02363751888', 'https://mitauba.dananggo.vn', 166, 0, 0, 1321, N'Gia truyền 50 năm', 'ACTIVE', NULL, '2026-10-08 02:50:51.046', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/mi-hoanh-thanh-tau-bay', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (7, 'RESTAURANT', N'Nhà hàng Mì Quảng Tú Quán', N'Không gian thưởng thức Mì Quảng chuẩn vị quê nhà với nước nhưn ninh từ xương ống và tôm đồng, rau sống 9 vị tươi mát.', N'123 Trần Cao Vân, Hải Châu, Đà Nẵng', 1, 16.0678, 108.2208, '02363888777', 'https://miquangtuquan.dananggo.vn', 87, 0, 0, 1151, N'Mì Quảng quê nhà', 'ACTIVE', NULL, '2026-10-16 04:16:27.200', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/mi-quang-tu-quan', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (92, 'RESTAURANT', N'Bánh Xèo Bà Dưỡng', N'Quán bánh xèo nem lụi trứ danh hơn 30 năm tại Đà Nẵng, vỏ bánh vàng ươm giòn rụm cùng nước chấm gan heo béo bùi độc nhất vô nhị.', N'K280/23 Hoàng Diệu, Bình Hiên', 1, 16.0612, 108.2175, '02363873168', 'https://banhxeobaduong.vn', NULL, 0, 0, 4800, N'Đặc sản số 1', 'ACTIVE', NULL, '2026-10-20 06:27:32.816', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/banh-xeo-ba-duong', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (93, 'RESTAURANT', N'Mì Quảng 1A Hải Phòng', N'Địa chỉ thưởng thức Mì Quảng truyền thống lâu đời của người dân xứ Quảng, nước nhưn sánh đậm đà kèm bánh tráng mè nướng giòn.', N'Số 1A Hải Phòng, Thạch Thang', 1, 16.0734, 108.2201, '02363827936', 'https://miquang1a.com', NULL, 0, 0, 3100, N'Mì Quảng gia truyền', 'ACTIVE', NULL, '2026-10-20 06:27:32.870', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/mi-quang-1a', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (94, 'RESTAURANT', N'Cơm Niêu Nhà Đỏ Đà Nẵng', N'Không gian ấm cúng gợi nhớ hương vị bữa cơm gia đình truyền thống miền Trung với cơm niêu đập giòn tan cùng cá bống kho tiêu, canh cua rau đay.', N'86 Nguyễn Tri Phương, Chính Gián', 2, 16.0645, 108.2045, '0905123456', 'https://comnieunhado.dananggo.vn', NULL, 0, 0, 2100, N'Ẩm thực gia đình', 'ACTIVE', NULL, '2026-10-20 06:27:32.910', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/com-nieu-nha-do', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (95, 'RESTAURANT', N'Bún Chả Cá Hờn', N'Thương hiệu bún chả cá lâu năm nổi danh xứ Đà với nước dùng nấu từ bí đỏ, cà chua và bắp ngọt lịm, chả cá thu dai giòn thơm nức.', N'113/3 Nguyễn Chí Thanh, Hải Châu 1', 1, 16.0712, 108.2223, '02363824567', 'https://bunchacahon.vn', NULL, 0, 0, 3600, N'Bún chả cá trứ danh', 'ACTIVE', NULL, '2026-10-20 06:27:32.953', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/bun-cha-ca-hon', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (96, 'RESTAURANT', N'Hải Sản Bé Mặn', N'Quán hải sản bình dân đông đúc nhất dọc bãi biển Sơn Trà, thực khách tự tay lựa chọn hải sản tươi rói vừa cập bến từ ghe tàu.', N'Lô 11 Võ Nguyên Giáp, Mạn Thái', 3, 16.0825, 108.2435, '0905252525', 'https://haisanbeman.vn', NULL, 0, 0, 5200, N'Hải sản bình dân', 'ACTIVE', NULL, '2026-10-20 06:27:32.990', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/hai-san-be-man', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (97, 'ATTRACTION', N'Sun World Bà Nà Hills', N'Thiên đường nghỉ dưỡng và vui chơi giải trí trên đỉnh núi Chúa ở độ cao 1.487m. Nổi tiếng với Cầu Vàng bàn tay khổng lồ, Làng Pháp cổ kính và tuyến cáp treo đạt nhiều kỷ lục thế giới.', N'Tuyến cáp treo Bà Nà - Suối Mơ, Thôn An Sơn, Hòa Ninh', 7, 15.9988, 107.9881, '02363791999', 'https://banahills.sunworld.vn', NULL, 0, 0, 8900, N'Biểu tượng du lịch', 'ACTIVE', NULL, '2026-10-20 06:27:33.030', '2026-12-01 12:07:38.518', N'https://dananggo.vn/ve/ba-na-hills', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (98, 'ATTRACTION', N'Bán Đảo Sơn Trà & Chùa Linh Ứng', N'Khu bảo tồn thiên nhiên đa dạng với tượng Phật Bà Quan Âm cao 67m hướng nhìn ra biển Đông, đỉnh Bàn Cờ huyền thoại và bãi biển nguyên sơ bao quanh.', N'Bán đảo Sơn Trà, Phường Thọ Quang', 3, 16.1008, 108.2774, '02363935567', 'https://sontra.danang.gov.vn', NULL, 0, 0, 7600, N'Lá phổi xanh Đà Nẵng', 'ACTIVE', NULL, '2026-10-20 06:27:33.053', '2026-12-01 12:07:38.518', N'https://dananggo.vn/tour/ban-dao-son-tra', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (99, 'ATTRACTION', N'Danh Thắng Ngũ Hành Sơn', N'Quần thể 5 ngọn núi đá vôi kỳ vĩ gắn liền với truyền thuyết ngũ hành (Kim, Mộc, Thủy, Hỏa, Thổ), lưu giữ hệ thống hang động huyền ảo, chùa chiền cổ kính và làng nghề đá mỹ nghệ Non Nước.', N'81 Huyền Trân Công Chúa, Hòa Hải', 4, 16.0044, 108.2635, '02363961114', 'https://nguhanhson.danang.gov.vn', NULL, 0, 0, 5100, N'Di tích quốc gia đặc biệt', 'ACTIVE', NULL, '2026-10-20 06:27:33.083', '2026-12-01 12:07:38.518', N'https://dananggo.vn/ve/ngu-hanh-son', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (100, 'ATTRACTION', N'Cầu Rồng & Cầu Tình Yêu Đà Nẵng', N'Cây cầu bắc qua sông Hàn có kiến trúc độc đáo mô phỏng con rồng thời Lý vươn mình ra biển lớn. Trở thành tâm điểm lễ hội với màn phun lửa và phun nước rực rỡ vào mỗi tối cuối tuần.', N'Đường Nguyễn Văn Linh nối dài Trần Hưng Đạo', 1, 16.0611, 108.2272, '02363822288', 'https://danangfantasticity.com/cau-rong', NULL, 0, 0, 9800, N'Biểu tượng thành phố', 'ACTIVE', NULL, '2026-10-20 06:27:33.103', '2026-12-01 12:07:38.518', N'https://dananggo.vn/diem-den/cau-rong', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (101, 'ATTRACTION', N'Bảo Tàng Điêu Khắc Chăm Đà Nẵng', N'Bảo tàng lưu giữ bộ sưu tập hiện vật nghệ thuật điêu khắc Champa quy mô lớn nhất thế giới, thành lập từ năm 1919 mang đậm dấu ấn kiến trúc Gothic hòa quyện nét đền tháp Chăm.', N'Số 02 Đường 2 Tháng 9, Bình Hiên', 1, 16.0597, 108.2236, '02363821039', 'https://chammuseum.vn', NULL, 0, 0, 2400, N'Di sản thế giới', 'ACTIVE', NULL, '2026-10-20 06:27:33.123', '2026-12-01 12:07:38.518', N'https://dananggo.vn/ve/bao-tang-cham', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (102, 'ATTRACTION', N'Bãi Biển Mỹ Khê', N'Bãi biển từng được tạp chí Forbes bình chọn là một trong những bãi biển quyến rũ nhất hành tinh với bờ cát trắng mịn thoai thoải, làn nước trong xanh ấm áp quanh năm.', N'Đường Võ Nguyên Giáp, Phước Mỹ', 3, 16.0683, 108.2468, '02363999111', 'https://danangfantasticity.com/bien-my-khe', NULL, 0, 0, 12500, N'Top bãi biển thế giới', 'ACTIVE', NULL, '2026-10-20 06:27:33.143', '2026-12-01 12:07:38.518', N'https://dananggo.vn/diem-den/bien-my-khe', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (370, 'ACCOMMODATION', N'Furama Resort Danang', N'Khu nghỉ dưỡng trên tuyến đường biển Võ Nguyên Giáp tại khu vực Ngũ Hành Sơn.

Hồ sơ thông tin công khai để tham khảo, không xác nhận cơ sở là đối tác DaNangGo. Giá đặt phòng và phòng trống cần xác nhận trực tiếp với cơ sở. Thông tin lưu trú bổ sung có nguồn và phạm vi đối chiếu riêng.
Nguồn chính thức: https://furamavietnam.com/the-resort/contact-us/
Ngày đối chiếu tên, địa chỉ, liên hệ: 2026-11-04', N'103–105 Võ Nguyên Giáp, phường Ngũ Hành Sơn, Đà Nẵng', 4, NULL, NULL, '+842363847333', 'https://furamavietnam.com/', NULL, 0, 0, 0, NULL, 'ACTIVE', NULL, '2026-11-04 15:13:23.446', '2026-11-04 23:49:04.404', NULL, 'furama-resort-danang', N'https://furamavietnam.com/the-resort/contact-us/', '2026-11-04');
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (371, 'ACCOMMODATION', N'Hilton Da Nang', N'Khách sạn trên đường Bạch Đằng, khu vực trung tâm bên sông Hàn.

Hồ sơ thông tin công khai để tham khảo, không xác nhận cơ sở là đối tác DaNangGo. Giá đặt phòng và phòng trống cần xác nhận trực tiếp với cơ sở. Thông tin lưu trú bổ sung có nguồn và phạm vi đối chiếu riêng.
Nguồn chính thức: https://www.hilton.com/en/hotels/daddvhi-hilton-da-nang/
Ngày đối chiếu tên, địa chỉ, liên hệ: 2026-11-04', N'50 Bạch Đằng, phường Hải Châu, Đà Nẵng', 1, 16.07259, 108.22441, '+842363874000', 'https://www.hilton.com/en/hotels/daddvhi-hilton-da-nang/', NULL, 0, 0, 0, NULL, 'ACTIVE', NULL, '2026-11-04 15:13:23.462', '2026-11-04 23:49:04.409', NULL, 'hilton-da-nang', N'https://www.hilton.com/en/hotels/daddvhi-hilton-da-nang/', '2026-11-04');
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (372, 'ACCOMMODATION', N'Hyatt Regency Danang Resort and Spa', N'Khu nghỉ dưỡng tại số 5 Trường Sa, khu vực Ngũ Hành Sơn, Đà Nẵng.

Hồ sơ thông tin công khai để tham khảo, không xác nhận cơ sở là đối tác DaNangGo. Giá đặt phòng và phòng trống cần xác nhận trực tiếp với cơ sở. Thông tin lưu trú bổ sung có nguồn và phạm vi đối chiếu riêng.
Nguồn chính thức: https://www.hyatt.com/hyatt-regency/en-US/danhr-hyatt-regency-danang-resort-and-spa/hotel-info
Ngày đối chiếu tên, địa chỉ, liên hệ: 2026-11-04', N'5 Trường Sa, phường Ngũ Hành Sơn, Đà Nẵng', 4, 16.01261, 108.26374, '+842363981234', 'https://www.hyatt.com/hyatt-regency/en-US/danhr-hyatt-regency-danang-resort-and-spa/hotel-info', NULL, 0, 0, 0, NULL, 'ACTIVE', NULL, '2026-11-04 15:13:23.467', '2026-11-04 23:49:04.409', NULL, 'hyatt-regency-danang', N'https://www.hyatt.com/hyatt-regency/en-US/danhr-hyatt-regency-danang-resort-and-spa/hotel-info', '2026-11-04');
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (373, 'ACCOMMODATION', N'HAIAN Beach Hotel & Spa', N'Khách sạn trên đường Võ Nguyên Giáp, khu vực biển Mỹ Khê; website cơ sở có thông tin về phòng hướng biển.

Hồ sơ thông tin công khai để tham khảo, không xác nhận cơ sở là đối tác DaNangGo. Giá đặt phòng và phòng trống cần xác nhận trực tiếp với cơ sở. Thông tin lưu trú bổ sung có nguồn và phạm vi đối chiếu riêng.
Nguồn chính thức: https://haianbeachhotelspa.com/vi/trang-chu/
https://haianbeachhotelspa.com/vi/accommodation/beachfront-oasis-2/
Ngày đối chiếu tên, địa chỉ, liên hệ: 2026-11-04', N'278 Võ Nguyên Giáp, Đà Nẵng', 4, 16.053044, 108.247528, '+842362228666', 'https://haianbeachhotelspa.com/', NULL, 0, 0, 0, NULL, 'ACTIVE', NULL, '2026-11-04 15:13:23.472', '2026-11-04 23:49:04.409', NULL, 'haian-beach-hotel-spa', N'https://haianbeachhotelspa.com/vi/trang-chu/', '2026-11-04');
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (374, 'ACCOMMODATION', N'Sala Danang Beach Hotel', N'Khách sạn trên đường Lâm Hoành, khu vực biển Mỹ Khê; website cơ sở giới thiệu các hạng phòng có hướng nhìn ra biển.

Hồ sơ thông tin công khai để tham khảo, không xác nhận cơ sở là đối tác DaNangGo. Giá đặt phòng và phòng trống cần xác nhận trực tiếp với cơ sở. Thông tin lưu trú bổ sung có nguồn và phạm vi đối chiếu riêng.
Nguồn chính thức: https://salahotelgroup.com/en/contact/
https://salahotelgroup.com/khachsansaladanangbeach/
Ngày đối chiếu tên, địa chỉ, liên hệ: 2026-11-04', N'36–38 Lâm Hoành, phường An Hải, Đà Nẵng', 3, NULL, NULL, '+842363658555', 'https://salahotelgroup.com/khachsansaladanangbeach/', NULL, 0, 0, 6, NULL, 'ACTIVE', NULL, '2026-11-04 15:13:23.477', '2026-11-04 23:49:04.414', NULL, 'sala-danang-beach', N'https://salahotelgroup.com/en/contact/', '2026-11-04');
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (377, 'ACCOMMODATION', N'Furama Resort Danang', N'Khu nghỉ dưỡng ven biển với kiến trúc kết hợp phong cách Việt Nam và Đông Dương.

Tên, địa chỉ và ảnh tham khảo từ cơ sở có thật tại Đà Nẵng. Tài khoản quản lý, trạng thái duyệt, đánh giá, giá và số phòng trong bản ghi này là dữ liệu giả lập để test; không thể hiện quan hệ đối tác thực tế hoặc giá bán của cơ sở.
Nguồn thông tin: https://furamavietnam.com/
Nguồn ảnh: https://furamavietnam.com/
Ảnh gốc: https://furamavietnam.com/wp-content/uploads/2024/07/Furama-Resort-Danang-Accommodation.jpg
Ngày đối chiếu: 2026-10-24', N'103–105 Võ Nguyên Giáp, Ngũ Hành Sơn, Đà Nẵng', 3, 16.0394, 108.2512, NULL, 'https://furamavietnam.com/', 167, 5, 8, 0, N'Test: điểm & giá phòng mẫu', 'ACTIVE', '2026-11-13 00:54:46.252', '2026-11-13 00:54:46.226', '2026-11-27 15:38:55.096', NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (378, 'ACCOMMODATION', N'Naman Retreat', N'Khu nghỉ dưỡng trên đường Trường Sa, có biệt thự hồ bơi và kiến trúc sử dụng tre, đá.

Tên, địa chỉ và ảnh tham khảo từ cơ sở có thật tại Đà Nẵng. Tài khoản quản lý, trạng thái duyệt, đánh giá, giá và số phòng trong bản ghi này là dữ liệu giả lập để test; không thể hiện quan hệ đối tác thực tế hoặc giá bán của cơ sở.
Nguồn thông tin: https://namanretreat.com/en
Nguồn ảnh: https://namanretreat.com/en
Ảnh gốc: https://namanbackend.mpoint.vn/uploads/images/background_homepage.jpg
Ngày đối chiếu: 2026-10-24', N'Đường Trường Sa, Ngũ Hành Sơn, Đà Nẵng', 3, 15.9892, 108.2715, NULL, 'https://namanretreat.com/', 168, 5, 3, 2, N'Test: điểm & giá phòng mẫu', 'ACTIVE', '2026-11-13 00:54:46.294', '2026-11-13 00:54:46.293', '2026-11-27 15:38:55.110', NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (379, 'ACCOMMODATION', N'TIA Wellness Resort', N'Khu nghỉ dưỡng ven biển tập trung vào chăm sóc sức khỏe và trải nghiệm nghỉ dưỡng.

Tên, địa chỉ và ảnh tham khảo từ cơ sở có thật tại Đà Nẵng. Tài khoản quản lý, trạng thái duyệt, đánh giá, giá và số phòng trong bản ghi này là dữ liệu giả lập để test; không thể hiện quan hệ đối tác thực tế hoặc giá bán của cơ sở.
Nguồn thông tin: https://tiawellnessresort.com/contact-us/
Nguồn ảnh: https://tiawellnessresort.com/
Ảnh gốc: https://tiawellnessresort.com/wp-content/uploads/2026/02/TIA-Wellness-Resort.webp
Ngày đối chiếu: 2026-10-24', N'109 Võ Nguyên Giáp, Ngũ Hành Sơn, Đà Nẵng', 3, 16.0321, 108.2534, NULL, 'https://tiawellnessresort.com/', 169, 4.8, 10, 0, N'Test: điểm & giá phòng mẫu', 'ACTIVE', '2026-11-13 00:54:46.303', '2026-11-13 00:54:46.300', '2026-11-27 15:38:55.120', NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (380, 'ACCOMMODATION', N'Rom Casa Hostel', N'Hostel tại khu An Thượng với các phòng được bố trí trong container tái sử dụng và không gian giao lưu.

Tên, địa chỉ và ảnh tham khảo từ cơ sở có thật tại Đà Nẵng. Tài khoản quản lý, trạng thái duyệt, đánh giá, giá và số phòng trong bản ghi này là dữ liệu giả lập để test; không thể hiện quan hệ đối tác thực tế hoặc giá bán của cơ sở.
Nguồn thông tin: https://romcasa.com/
Nguồn ảnh: https://romcasa.com/
Ảnh gốc: https://img1.wsimg.com/isteam/ip/63f866b8-5a60-4bce-9320-e95d88a40237/Room%20entry%20balcony.jpeg
Ngày đối chiếu: 2026-10-24', N'47 An Thượng 4, Mỹ An, Ngũ Hành Sơn, Đà Nẵng', 3, 16.0552, 108.2451, NULL, 'https://romcasa.com/', 170, 4.8, 5, 0, N'Test: điểm & giá phòng mẫu', 'ACTIVE', '2026-11-13 00:54:46.313', '2026-11-13 00:54:46.310', '2026-11-27 15:38:55.126', NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (381, 'ACCOMMODATION', N'Scala Hostel', N'Hostel trên đường Hồ Nghinh, có phòng riêng, phòng tập thể, hồ bơi và khu sinh hoạt chung.

Tên, địa chỉ và ảnh tham khảo từ cơ sở có thật tại Đà Nẵng. Tài khoản quản lý, trạng thái duyệt, đánh giá, giá và số phòng trong bản ghi này là dữ liệu giả lập để test; không thể hiện quan hệ đối tác thực tế hoặc giá bán của cơ sở.
Nguồn thông tin: https://scalahostel.com/
Nguồn ảnh: https://scalahostel.com/
Ảnh gốc: https://scalahostel.com/assets/exterior-building-and-pool.jpg
Ngày đối chiếu: 2026-10-24', N'102 Hồ Nghinh, An Hải, Đà Nẵng', 2, 16.0641, 108.2098, NULL, 'https://scalahostel.com/', 171, 4.7, 6, 0, N'Test: điểm & giá phòng mẫu', 'ACTIVE', '2026-11-13 00:54:46.318', '2026-11-13 00:54:46.316', '2026-11-27 15:38:55.133', NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (382, 'ACCOMMODATION', N'The Backpacker Hostel & Spa', N'Hostel tại khu Phước Mỹ, có phòng tập thể và các không gian phục vụ khách du lịch bụi.

Tên, địa chỉ và ảnh tham khảo từ cơ sở có thật tại Đà Nẵng. Tài khoản quản lý, trạng thái duyệt, đánh giá, giá và số phòng trong bản ghi này là dữ liệu giả lập để test; không thể hiện quan hệ đối tác thực tế hoặc giá bán của cơ sở.
Nguồn thông tin: https://www.hostelworld.com/hostels/p/320930/the-backpacker-hostel-and-spa/
Nguồn ảnh: https://www.hostelworld.com/hostels/p/320930/the-backpacker-hostel-and-spa/
Ảnh gốc: https://a.hwstatic.com/image/upload/f_auto,q_auto,h_320,c_limit,e_sharpen,e_improve,e_vibrance:60/propertyimages/3/320930/ryg0zvi0shmzrulfydne.jpg
Ngày đối chiếu: 2026-10-24', N'27 Nguyễn Đình, An Hải, Đà Nẵng', 2, 16.0672, 108.2185, NULL, NULL, 172, 4.7, 3, 0, N'Test: điểm & giá phòng mẫu', 'ACTIVE', '2026-11-13 00:54:46.333', '2026-11-13 00:54:46.333', '2026-11-27 15:38:55.140', NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (383, 'ACCOMMODATION', N'Mộc House Homestay', N'Homestay trong khu Võ Văn Kiệt, có không gian nội thất sử dụng gỗ và cây xanh.

Tên, địa chỉ và ảnh tham khảo từ cơ sở có thật tại Đà Nẵng. Tài khoản quản lý, trạng thái duyệt, đánh giá, giá và số phòng trong bản ghi này là dữ liệu giả lập để test; không thể hiện quan hệ đối tác thực tế hoặc giá bán của cơ sở.
Nguồn thông tin: https://www.findglocal.com/VN/Da-Nang/302024650626570/M%E1%BB%99c-House-Homestay
Nguồn ảnh: https://motogo.vn/homestay-da-nang-gan-bien/
Ảnh gốc: https://motogo.vn/wp-content/uploads/2023/04/homestay-da-nang-gan-bien.jpg
Ngày đối chiếu: 2026-10-24', N'K39 H02/06 Võ Văn Kiệt, Sơn Trà, Đà Nẵng', 2, 16.0588, 108.2412, NULL, NULL, 173, 4.5, 8, 2, N'Test: điểm & giá phòng mẫu', 'ACTIVE', '2026-11-13 00:54:46.338', '2026-11-13 00:54:46.336', '2026-11-27 15:38:55.143', NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (384, 'ACCOMMODATION', N'Banana Flower Homestay', N'Homestay ở đường Nguyễn Du, khu vực trung tâm Hải Châu, với phòng nghỉ mang phong cách ấm cúng.

Tên, địa chỉ và ảnh tham khảo từ cơ sở có thật tại Đà Nẵng. Tài khoản quản lý, trạng thái duyệt, đánh giá, giá và số phòng trong bản ghi này là dữ liệu giả lập để test; không thể hiện quan hệ đối tác thực tế hoặc giá bán của cơ sở.
Nguồn thông tin: https://www.airbnb.com/rooms/34720971
Nguồn ảnh: https://mia.vn/cam-nang-du-lich/cung-banana-flower-homestay-tim-ve-chon-an-yen-nuoi-duong-tam-hon-ban-6520
Ảnh gốc: https://mia.vn/media/uploads/blog-du-lich/cung-banana-flower-homestay-tim-ve-chon-an-yen-nuoi-duong-tam-hon-ban-1-1655044375.jpg
Ngày đối chiếu: 2026-10-24', N'85 Nguyễn Du, Thạch Thang, Hải Châu, Đà Nẵng', 1, 16.0685, 108.2211, NULL, NULL, 174, 4.5, 4, 0, N'Test: điểm & giá phòng mẫu', 'ACTIVE', '2026-11-13 00:54:46.348', '2026-11-13 00:54:46.343', '2026-11-27 15:38:55.150', NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (385, 'ACCOMMODATION', N'Little Flower Homestay', N'Homestay trên đường Hoàng Đức Lương với phong cách vintage và không gian sân vườn.

Tên, địa chỉ và ảnh tham khảo từ cơ sở có thật tại Đà Nẵng. Tài khoản quản lý, trạng thái duyệt, đánh giá, giá và số phòng trong bản ghi này là dữ liệu giả lập để test; không thể hiện quan hệ đối tác thực tế hoặc giá bán của cơ sở.
Nguồn thông tin: https://danangopentour.vn/vn/homestay-da-nang-little-flower.html
Nguồn ảnh: https://danangopentour.vn/vn/homestay-da-nang-little-flower.html
Ảnh gốc: https://danangopentour.vn/uploads/images/images/Homestay-Da%20Nang-Little-Flower.jpg
Ngày đối chiếu: 2026-10-24', N'72 Hoàng Đức Lương, An Hải Bắc, Sơn Trà, Đà Nẵng', 2, 16.0715, 108.2239, NULL, NULL, 175, 4.4, 5, 4, N'Test: điểm & giá phòng mẫu', 'ACTIVE', '2026-11-13 00:54:46.353', '2026-11-13 00:54:46.350', '2026-11-27 15:38:55.156', NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (386, 'ACCOMMODATION', N'Dolphin Hotel and Apartment', N'Cơ sở lưu trú dạng khách sạn và căn hộ trên đường Tân Thuận, gần biển Mỹ Khê.

Tên, địa chỉ và ảnh tham khảo từ cơ sở có thật tại Đà Nẵng. Tài khoản quản lý, trạng thái duyệt, đánh giá, giá và số phòng trong bản ghi này là dữ liệu giả lập để test; không thể hiện quan hệ đối tác thực tế hoặc giá bán của cơ sở.
Nguồn thông tin: https://www.booking.com/hotel/vn/dolphin-and-apartment.html
Nguồn ảnh: https://dolphinhotelandapartment.top/
Ảnh gốc: https://cf.bstatic.com/xdata/images/hotel/max1024x768/243065609.jpg?k=d3b894d5e209a1d2c51c5366c645937338b37f5dbd8e86515f2072234077c80f&o=&hp=1
Ngày đối chiếu: 2026-10-24', N'09 Tân Thuận, Mân Thái, Sơn Trà, Đà Nẵng', 2, 16.0548, 108.2458, NULL, NULL, 176, 4.3, 6, 2, N'Test: điểm & giá phòng mẫu', 'ACTIVE', '2026-11-13 00:54:46.359', '2026-11-13 00:54:46.353', '2026-11-27 15:38:55.160', NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (387, 'ACCOMMODATION', N'Sanayen Villa & Residences', N'Cơ sở lưu trú tại đường Đỗ Thế Chấp, có không gian kiến trúc kết hợp nét Nhật Bản và Marrakesh.

Tên, địa chỉ và ảnh tham khảo từ cơ sở có thật tại Đà Nẵng. Tài khoản quản lý, trạng thái duyệt, đánh giá, giá và số phòng trong bản ghi này là dữ liệu giả lập để test; không thể hiện quan hệ đối tác thực tế hoặc giá bán của cơ sở.
Nguồn thông tin: https://minova.vn/blog/portfolio-items/sanayen-villa-n-residences/
Nguồn ảnh: https://minova.vn/blog/portfolio-items/sanayen-villa-n-residences/
Ảnh gốc: https://minova.vn/wp-content/uploads/2023/04/1-5.png
Ngày đối chiếu: 2026-10-24', N'15 Đỗ Thế Chấp, Phước Mỹ, Sơn Trà, Đà Nẵng', 2, 16.0615, 108.2432, NULL, NULL, 177, 4.3, 3, 0, N'Test: điểm & giá phòng mẫu', 'ACTIVE', '2026-11-13 00:54:46.363', '2026-11-13 00:54:46.360', '2026-11-27 15:38:55.170', NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (388, 'ACCOMMODATION', N'Lantana House Boutique Da Nang', N'Cơ sở căn hộ lưu trú tại Mỹ Khê 1, có không gian bếp và hồ bơi trên sân thượng.

Tên, địa chỉ và ảnh tham khảo từ cơ sở có thật tại Đà Nẵng. Tài khoản quản lý, trạng thái duyệt, đánh giá, giá và số phòng trong bản ghi này là dữ liệu giả lập để test; không thể hiện quan hệ đối tác thực tế hoặc giá bán của cơ sở.
Nguồn thông tin: https://www.booking.com/hotel/vn/lantana-house-boutique-da-nang-by-haviland.en-gb.html
Nguồn ảnh: https://www.vietnambooking.com/hotel/vietnam/lantana-house-boutique-da-nang-by-haviland.html
Ảnh gốc: https://cdn2.vietnambooking.com/wp-content/uploads/hotel_pro/hotel_444954/bd646d0870fd0a44099b2c2fd2ac1a3b.jpg
Ngày đối chiếu: 2026-10-24', N'02 Mỹ Khê 1, Phước Mỹ, Sơn Trà, Đà Nẵng', 2, 16.0528, 108.2448, NULL, 'https://havilandhouse.com/lantana-house-boutique-da-nang-by-haviland', 178, 4.2, 5, 20, N'Test: điểm & giá phòng mẫu', 'ACTIVE', '2026-11-13 00:54:46.368', '2026-11-13 00:54:46.366', '2026-11-27 15:38:55.176', NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (389, 'ACCOMMODATION', N'Sala Danang Beach Hotel', N'Khách sạn thuộc hệ thống Sala, nằm trên đường Lâm Hoành tại khu vực biển Mỹ Khê.

Tên, địa chỉ và ảnh tham khảo từ cơ sở có thật tại Đà Nẵng. Tài khoản quản lý, trạng thái duyệt, đánh giá, giá và số phòng trong bản ghi này là dữ liệu giả lập để test; không thể hiện quan hệ đối tác thực tế hoặc giá bán của cơ sở.
Nguồn thông tin: https://salahotelgroup.com/khachsansaladanangbeach/
Nguồn ảnh: https://salahotelgroup.com/khachsansaladanangbeach/
Ảnh gốc: https://salahotelgroup.com/wp-content/uploads/2025/09/DJI_0152-HDR-edit-V3-copy-2-e1758767134913.jpg
Ngày đối chiếu: 2026-10-24', N'36–38 Lâm Hoành, An Hải, Đà Nẵng', 2, 16.0618, 108.2465, NULL, 'https://salahotelgroup.com/khachsansaladanangbeach/', 179, 4, 7, 0, N'Test: điểm & giá phòng mẫu', 'ACTIVE', '2026-11-13 00:54:46.373', '2026-11-13 00:54:46.370', '2026-11-27 15:38:55.183', NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (390, 'ACCOMMODATION', N'HAIAN Beach Hotel & Spa', N'Khách sạn trên đường biển Võ Nguyên Giáp, có hồ bơi và không gian nghỉ hướng biển.

Tên, địa chỉ và ảnh tham khảo từ cơ sở có thật tại Đà Nẵng. Tài khoản quản lý, trạng thái duyệt, đánh giá, giá và số phòng trong bản ghi này là dữ liệu giả lập để test; không thể hiện quan hệ đối tác thực tế hoặc giá bán của cơ sở.
Nguồn thông tin: https://haianbeachhotelspa.com/
Nguồn ảnh: https://haianbeachhotelspa.com/
Ảnh gốc: https://haianbeachhotelspa.com/wp-content/uploads/2023/11/Image-Home-HAB.webp
Ngày đối chiếu: 2026-10-24', N'278 Võ Nguyên Giáp, Đà Nẵng', 3, 16.0564, 108.2469, NULL, 'https://haianbeachhotelspa.com/', 180, 4, 3, 2, N'Test: điểm & giá phòng mẫu', 'ACTIVE', '2026-11-13 00:54:46.378', '2026-11-13 00:54:46.376', '2026-11-27 15:38:55.190', NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (391, 'ACCOMMODATION', N'Monarque Hotel Danang', N'Khách sạn mang phong cách tân cổ điển trên đường Võ Nguyên Giáp, hướng ra biển Mỹ Khê.

Tên, địa chỉ và ảnh tham khảo từ cơ sở có thật tại Đà Nẵng. Tài khoản quản lý, trạng thái duyệt, đánh giá, giá và số phòng trong bản ghi này là dữ liệu giả lập để test; không thể hiện quan hệ đối tác thực tế hoặc giá bán của cơ sở.
Nguồn thông tin: https://monarquehotel.vn/en/
Nguồn ảnh: https://monarquehotel.vn/en/
Ảnh gốc: https://monarquehotel.vn/wp-content/uploads/2025/09/Asset-27@1920-scaled.webp
Ngày đối chiếu: 2026-10-24', N'238 Võ Nguyên Giáp, An Hải, Đà Nẵng', 2, 16.0642, 108.2462, NULL, 'https://monarquehotel.vn/en/', 181, 3.6, 5, 6, N'Test: điểm & giá phòng mẫu', 'ACTIVE', '2026-11-13 00:54:46.383', '2026-11-13 00:54:46.383', '2026-11-27 15:38:55.203', NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (403, 'RESTAURANT', N'Lẩu Cá Cu Sông Hàn', N'Nhà hàng chuyên các món lẩu cá biển tươi sống đặc trưng Đà Nẵng như cá cu, cá bớp, cá mú nấu chua cay kiểu miền Trung.', N'158 Trần Hưng Đạo, Nại Hiên Đông', 3, 16.0772, 108.2314, '02363918899', 'https://laucacusonghan.dananggo.vn', NULL, 0, 0, 2651, N'Đặc sản Lẩu cá biển', 'ACTIVE', NULL, '2026-11-27 15:37:42.630', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/lau-ca-cu-song-han', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (404, 'RESTAURANT', N'Lẩu Cá Đuối & Hải Sản Nam Ô', N'Quán lẩu cá đuối bình dân sát bờ biển Nguyễn Tất Thành, nổi tiếng với nồi lẩu măng chua sụn cá đuối giòn sần sật và gỏi cá Nam Ô.', N'412 Nguyễn Tất Thành, Hòa Hiệp Nam', 5, 16.1085, 108.1362, '0905888123', 'https://laucaduoinamo.dananggo.vn', NULL, 0, 0, 1850, N'Lẩu cá bình dân', 'ACTIVE', NULL, '2026-11-27 15:37:42.700', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/lau-ca-duoi-nam-o', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (405, 'RESTAURANT', N'Bánh Canh Ruộng Phương', N'Quán bánh canh bình dân nức tiếng Đà Nẵng dưới chân cầu Thuận Phước, sợi bánh canh bột gạo dai mềm cùng cá nướng xé tay và quẩy giòn.', N'K27/03 Hà Thị Thân, An Hải Trung', 3, 16.0631, 108.2342, '0905333444', 'https://banhcanhruong.dananggo.vn', NULL, 0, 0, 2950, N'Đặc sản bình dân', 'ACTIVE', NULL, '2026-11-27 15:37:42.740', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/banh-canh-ruong-phuong', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (406, 'RESTAURANT', N'Bánh Canh Cá Lóc Thanh Hương', N'Bánh canh cá lóc đồng phi lê không xương, nước dùng trong ngọt đậm hương củ nén và ớt bột chưng cay nồng ấm áp.', N'130 Lê Đình Dương, Nam Dương', 1, 16.0604, 108.2195, '02363829111', 'https://banhcanhthanhhuong.dananggo.vn', NULL, 0, 0, 1920, N'Bánh canh cá lóc', 'ACTIVE', NULL, '2026-11-27 15:37:42.786', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/banh-canh-thanh-huong', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (407, 'RESTAURANT', N'Chè Sầu Liên Đà Nẵng', N'Thương hiệu chè sầu riêng và tàu hũ đá nổi tiếng bậc nhất Đà Nẵng, vị ngọt béo thanh mát từ cơm sầu riêng chín cây và nước cốt dừa tươi.', N'189 Hoàng Diệu, Nam Dương', 1, 16.0628, 108.2182, '02363582582', 'https://chesaulien.vn', NULL, 0, 0, 6801, N'Thiên đường ăn vặt', 'ACTIVE', NULL, '2026-11-27 15:37:42.836', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/che-sau-lien', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (408, 'RESTAURANT', N'Bánh Tráng Kẹp Dì Hoa & Ăn Vặt Chợ Cồn', N'Tọa độ ăn vặt trứ danh của giới trẻ Đà Nẵng với bánh tráng kẹp nướng than hồng, ốc hút cay xè và mít trộn da heo.', N'62/2A Núi Thành, Hòa Thuận Đông', 1, 16.0518, 108.2219, '0905678910', 'https://banhtrangkepdihoa.dananggo.vn', NULL, 0, 0, 3400, N'Ăn vặt số 1 Đà Thành', 'ACTIVE', NULL, '2026-11-27 15:37:42.893', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/banh-trang-kep-di-hoa', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (409, 'RESTAURANT', N'Cà Phê Sân Thượng Việt Ơi', N'Quán cà phê sân thượng ngắm trọn tầm mắt cầu Rồng và sông Hàn thơ mộng, nổi tiếng với cà phê muối Huế và cà phê dừa Đà Nẵng.', N'102 Bạch Đằng, Hải Châu 1', 1, 16.0682, 108.2249, '0905112233', 'https://caphevietoi.dananggo.vn', NULL, 0, 0, 4100, N'View sông Hàn cực đỉnh', 'ACTIVE', NULL, '2026-11-27 15:37:42.956', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/ca-phe-viet-oi', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (410, 'RESTAURANT', N'Sơn Trà Marina Café & Lounge', N'Tổ hợp cà phê và ẩm thực mang kiến trúc Santorini trắng xanh bên vịnh biển Sơn Trà, điểm check-in hoàng hôn đẹp nhất Đà Nẵng.', N'Hồ Xanh, Đường Hoàng Sa, Thọ Quang', 3, 16.1032, 108.2541, '0905998877', 'https://sontramarina.vn', NULL, 0, 0, 5900, N'Santorini bên vịnh biển', 'ACTIVE', NULL, '2026-11-27 15:37:43.006', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/son-tra-marina', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (411, 'RESTAURANT', N'Đặc Sản Trần - Bánh Tráng Cuốn Thịt Heo', N'Hệ thống nhà hàng đặc sản nổi tiếng Đà Nẵng với món bánh tráng phơi sương cuốn thịt heo hai đầu da, rau rừng và mắm nêm cá cơm nguyên chất.', N'04 Lê Duẩn, Hải Châu 1', 1, 16.0721, 108.2215, '02363849555', 'https://dacsantran.vn', NULL, 0, 0, 5100, N'Đặc sản trứ danh', 'ACTIVE', NULL, '2026-11-27 15:37:43.053', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/dac-san-tran', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (412, 'RESTAURANT', N'Bê Thui Cầu Mống Mười', N'Đặc sản bê thui Cầu Mống trứ danh vùng ven sông Cẩm Lệ, thịt bê tơ thui rơm vàng ươm da giòn thịt tái hồng mềm ngọt chấm mắm cái cá cơm.', N'138 Nguyễn Hữu Thọ, Hòa Thuận Tây', 6, 16.0315, 108.2104, '02363699777', 'https://bethuimuoi.dananggo.vn', NULL, 0, 0, 2450, N'Đặc sản Cẩm Lệ', 'ACTIVE', NULL, '2026-11-27 15:37:43.093', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/be-thui-cau-mong-muoi', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (413, 'RESTAURANT', N'Gà Nướng Cơm Lam Hòa Bắc', N'Ẩm thực sinh thái núi rừng Hòa Vang với gà đồi thả vườn nướng mắc khén, cơm lam ống tre nếp nương thơm dẻo bên dòng sông Cu Đê.', N'Thôn Tà Lang, Xã Hòa Bắc', 7, 16.1225, 108.0412, '0905444888', 'https://ganuonghoabac.dananggo.vn', NULL, 0, 0, 1780, N'Ẩm thực núi rừng', 'ACTIVE', NULL, '2026-11-27 15:37:43.130', '2026-12-01 12:07:38.518', N'https://dananggo.vn/dat-ban/ga-nuong-com-lam-hoa-bac', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (414, 'ACCOMMODATION', N'An Thượng Beach Homestay', N'Homestay phong cách nhiệt đới cách bãi biển Mỹ Khê chỉ 3 phút đi bộ, có sân vườn xanh mát, bếp chung tiện nghi và sân thượng ngắm gió biển.', N'26 An Thượng 4, Mỹ An', 4, 16.0512, 108.2462, '0905212121', 'https://anthuonghomestay.dananggo.vn', NULL, 0, 0, 1850, N'Sát biển Mỹ Khê', 'ACTIVE', NULL, '2026-11-27 15:37:43.316', '2026-12-01 12:07:38.518', N'https://dananggo.vn/luu-tru/an-thuong-beach-homestay', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (415, 'ACCOMMODATION', N'Han River View Boutique Homestay', N'Homestay thiết kế Indochine tinh tế ngay trung tâm Hải Châu, ban công hướng sông Hàn và cầu Rồng, thuận tiện dạo phố đêm.', N'45 Trần Phú, Hải Châu 1', 1, 16.0695, 108.2238, '0905323232', 'https://hanriverhomestay.dananggo.vn', NULL, 0, 0, 2200, N'View sông Hàn', 'ACTIVE', NULL, '2026-11-27 15:38:55.280', '2026-12-01 12:07:38.518', N'https://dananggo.vn/luu-tru/han-river-view-homestay', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (416, 'ACCOMMODATION', N'Sơn Trà Sea Breeze Homestay', N'Homestay xinh xắn rợp bóng dừa xanh gần bãi tắm Phạm Văn Đồng và bán đảo Sơn Trà, không gian yên bình như ngôi nhà thứ hai.', N'112 Hà Bổng, Phước Mỹ', 3, 16.0668, 108.2449, '0905434343', 'https://sontraseabreeze.dananggo.vn', NULL, 0, 0, 1640, N'Cách biển 150m', 'ACTIVE', NULL, '2026-11-27 15:38:55.330', '2026-12-01 12:07:38.518', N'https://dananggo.vn/luu-tru/son-tra-sea-breeze-homestay', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (417, 'ACCOMMODATION', N'Hòa Bắc Eco Valley Homestay', N'Homestay sinh thái nghỉ dưỡng giữa thung lũng Hòa Bắc xanh mướt bên dòng sông Cu Đê, có hồ bơi suối tự nhiên và khu nướng BBQ ngoài trời.', N'Thôn Nam Yên, Xã Hòa Bắc', 7, 16.1204, 108.0518, '0905545454', 'https://hoabaceco.dananggo.vn', NULL, 0, 0, 1486, N'Homestay sinh thái đồi núi', 'ACTIVE', NULL, '2026-11-27 15:38:55.363', '2026-12-01 12:07:38.518', N'https://dananggo.vn/luu-tru/hoa-bac-eco-valley-homestay', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (418, 'ACCOMMODATION', N'The Lena Pool Villa & Homestay', N'Homestay cao cấp tích hợp hồ bơi nước mặn giữa sân vườn nhiệt đới tại trung tâm Hải Châu, thiết kế Địa Trung Hải sang trọng.', N'68 Nguyễn Chí Thanh, Hải Châu 1', 1, 16.0719, 108.2214, '0905656565', 'https://lenahomestay.dananggo.vn', NULL, 0, 0, 2150, N'Homestay có hồ bơi', 'ACTIVE', NULL, '2026-11-27 15:38:55.400', '2026-12-01 12:07:38.518', N'https://dananggo.vn/luu-tru/the-lena-pool-homestay', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (419, 'ACCOMMODATION', N'Nam Ô Coastal Village Homestay', N'Homestay bình yên sát vịnh biển Nguyễn Tất Thành và rạn Nam Ô, giá sinh viên cực kỳ tiết kiệm dành cho tín đồ phượt đèo Hải Vân.', N'89 Nguyễn Tất Thành, Xuân Hà', 5, 16.0912, 108.1645, '0905767676', 'https://namohomestay.dananggo.vn', NULL, 0, 0, 1120, N'Giá tiết kiệm sát biển', 'ACTIVE', NULL, '2026-11-27 15:38:55.440', '2026-12-01 12:07:38.518', N'https://dananggo.vn/luu-tru/nam-o-coastal-homestay', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (420, 'ACCOMMODATION', N'Cẩm Lệ Riverside Garden Homestay', N'Homestay nhà vườn yên tĩnh bên bờ sông Cẩm Lệ, không gian xanh mát với giàn hoa giấy và hồ cá Koi thư thái.', N'54 Thăng Long, Khuê Trung', 6, 16.0245, 108.2162, '0905878787', 'https://camlehomestay.dananggo.vn', NULL, 0, 0, 980, N'Nhà vườn ven sông', 'ACTIVE', NULL, '2026-11-27 15:38:55.473', '2026-12-01 12:07:38.518', N'https://dananggo.vn/luu-tru/cam-le-garden-homestay', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (421, 'ACCOMMODATION', N'Mỹ Khê Boho Chic Homestay', N'Homestay phong cách Bohemian trẻ trung rực rỡ sắc màu tại quận Sơn Trà, điểm lưu trú yêu thích của các cặp đôi và tín đồ sống ảo.', N'39 Lâm Hoành, Phước Mỹ', 3, 16.0621, 108.2456, '0905989898', 'https://mykheboho.dananggo.vn', NULL, 0, 0, 1790, N'Check-in Boho sát biển', 'ACTIVE', NULL, '2026-11-27 15:38:55.510', '2026-12-01 12:07:38.518', N'https://dananggo.vn/luu-tru/my-khe-boho-homestay', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (422, 'ACCOMMODATION', N'Non Nước Zen Garden Homestay', N'Homestay thiền định nằm dưới chân danh thắng Ngũ Hành Sơn và bãi biển Non Nước, không gian tĩnh lặng ngập tràn hương sả chanh.', N'18 Huyền Trân Công Chúa, Hòa Hải', 4, 16.0068, 108.2642, '0905191919', 'https://nonnuoczen.dananggo.vn', NULL, 0, 0, 1560, N'Không gian Thiền & Biển', 'ACTIVE', NULL, '2026-11-27 15:38:55.543', '2026-12-01 12:07:38.518', N'https://dananggo.vn/luu-tru/non-nuoc-zen-homestay', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (423, 'ACCOMMODATION', N'Novotel Danang Premier Han River', N'Khách sạn 5 sao quốc tế biểu tượng bên bờ Tây sông Hàn với hồ bơi ngoài trời, hệ thống nhà hàng Âu - Á và Sky36 Bar cao nhất Đà Nẵng.', N'36 Bạch Đằng, Thạch Thang', 1, 16.0776, 108.2244, '02363929999', 'https://novotel-danang-premier.com', NULL, 0, 0, 6200, N'Khách sạn 5★ Sông Hàn', 'ACTIVE', NULL, '2026-11-27 15:38:55.576', '2026-12-01 12:07:38.518', N'https://dananggo.vn/luu-tru/novotel-danang-premier', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (424, 'ACCOMMODATION', N'A La Carte Da Nang Beach Apartment', N'Tổ hợp căn hộ khách sạn 4 sao đối diện bãi biển Mỹ Khê, nổi tiếng với hồ bơi vô cực trên tầng thượng đầu tiên tại Việt Nam.', N'200 Võ Nguyên Giáp, Phước Mỹ', 3, 16.0691, 108.2458, '02363959555', 'https://alacartedanangbeach.com', NULL, 0, 0, 4700, N'Hồ bơi vô cực tầng thượng', 'ACTIVE', NULL, '2026-11-27 15:38:55.616', '2026-12-01 12:07:38.518', N'https://dananggo.vn/luu-tru/a-la-carte-danang-beach', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (425, 'ACCOMMODATION', N'Mercure Danang French Village Bana Hills', N'Khu nghỉ dưỡng 4 sao mang kiến trúc Làng Pháp cổ điển châu Âu thế kỷ 19 trên đỉnh Bà Nà Hills quanh năm mây phủ.', N'Đỉnh Núi Chúa Bà Nà Hills, Hòa Ninh', 7, 15.9975, 107.9892, '02363799888', 'https://mercure-danang-banahills.com', NULL, 0, 0, 5400, N'Nghỉ dưỡng trên mây', 'ACTIVE', NULL, '2026-11-27 15:38:55.660', '2026-12-01 12:07:38.518', N'https://dananggo.vn/luu-tru/mercure-bana-hills', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (426, 'ACCOMMODATION', N'Danang Backpackers Beach Hostel', N'Hostel năng động cách bãi biển Mỹ Khê 200m, không gian giao lưu quốc tế sôi động với quầy bar sân thượng và mức giá siêu tiết kiệm.', N'14 An Thượng 2, Mỹ An', 4, 16.0508, 108.2454, '0905141414', 'https://danangbackpackers.dananggo.vn', NULL, 0, 0, 2300, N'Chỉ từ 150k/đêm', 'ACTIVE', NULL, '2026-11-27 15:38:55.693', '2026-12-01 12:07:38.518', N'https://dananggo.vn/luu-tru/danang-backpackers-hostel', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (427, 'ACCOMMODATION', N'Thanh Bình Central Hotel', N'Khách sạn 3 sao tiện nghi ngay trung tâm quận Thanh Khê, cách sân bay quốc tế Đà Nẵng và ga tàu chỉ 5 phút di chuyển.', N'245 Điện Biên Phủ, Chính Gián', 2, 16.0658, 108.1984, '02363722888', 'https://thanhbinhhotel.dananggo.vn', NULL, 0, 0, 1768, N'Gần sân bay & trung tâm', 'ACTIVE', NULL, '2026-11-27 15:38:55.730', '2026-12-01 12:07:38.518', N'https://dananggo.vn/luu-tru/thanh-binh-central-hotel', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (428, 'ATTRACTION', N'Đỉnh Bàn Cờ - Bán Đảo Sơn Trà', N'Đỉnh núi cao gần 700m trên bán đảo Sơn Trà, nơi đặt bức tượng Đế Thích đánh cờ giữa mây trời và góc nhìn toàn cảnh vịnh biển Đà Nẵng hùng vĩ.', N'Đường lên Đỉnh Bàn Cờ, Thọ Quang', 3, 16.1185, 108.2589, '02363935588', 'https://sontra.danang.gov.vn/dinh-ban-co', NULL, 0, 0, 4300, N'Nóc nhà Đà Nẵng', 'ACTIVE', NULL, '2026-11-27 15:38:55.893', '2026-12-01 12:07:38.518', N'https://dananggo.vn/diem-den/dinh-ban-co', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (429, 'ATTRACTION', N'Đèo Hải Vân & Hải Vân Quan', N'Cung đường đèo ven biển ngoạn mục bậc nhất Việt Nam mệnh danh Thiên hạ đệ nhất hùng quan, nơi giao thoa giữa núi rừng Trường Sơn và vịnh Lăng Cô - Đà Nẵng.', N'Đỉnh Đèo Hải Vân, Hòa Hiệp Bắc', 5, 16.1882, 108.1304, '02363842222', 'https://danangfantasticity.com/deo-hai-van', NULL, 0, 0, 6900, N'Đệ nhất hùng quan', 'ACTIVE', NULL, '2026-11-27 15:38:55.920', '2026-12-01 12:07:38.518', N'https://dananggo.vn/diem-den/deo-hai-van', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (430, 'ATTRACTION', N'Khu Sinh Thái Suối Hoa Hòa Vang', N'Thung lũng sinh thái rừng nguyên sinh mát lành với thác nước tự nhiên, thảm hoa rừng rực rỡ và các hoạt động dã ngoại bên suối.', N'Thôn Phú Túc, Xã Hòa Phú', 7, 15.9752, 108.0512, '02363681666', 'https://suoihoa.dananggo.vn', NULL, 0, 0, 2100, N'Dã ngoại thiên nhiên', 'ACTIVE', NULL, '2026-11-27 15:38:55.940', '2026-12-01 12:07:38.518', N'https://dananggo.vn/ve/khu-sinh-thai-suoi-hoa', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (431, 'ATTRACTION', N'Công Viên Suối Khoáng Nóng Núi Thần Tài', N'Khu nghỉ dưỡng tắm khoáng nóng, tắm bùn, onsen Nhật Bản và công viên nước giữa rừng nguyên sinh Bà Nà - Núi Chúa.', N'QL14G, Thôn Phú Túc, Hòa Phú', 7, 15.9665, 108.0342, '0898181777', 'https://nuithantai.vn', NULL, 0, 0, 5604, N'Khoáng nóng thiên nhiên', 'ACTIVE', NULL, '2026-11-27 15:38:55.956', '2026-12-01 12:07:38.518', N'https://dananggo.vn/ve/nui-than-tai', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (432, 'ATTRACTION', N'Công Viên Châu Á - Asia Park (Da Nang Downtown)', N'Tổ hợp giải trí sôi động trung tâm Đà Nẵng với vòng quay mặt trời Sun Wheel cao 115m, chợ đêm VUI-Fest và hàng chục trò chơi cảm giác mạnh.', N'Số 01 Phan Đăng Lưu, Hòa Cường Bắc', 1, 16.0398, 108.2281, '02363681666', 'https://asiapark.sunworld.vn', NULL, 0, 0, 4854, N'Vòng quay Sun Wheel', 'ACTIVE', NULL, '2026-11-27 15:38:55.976', '2026-12-01 12:07:38.518', N'https://dananggo.vn/ve/asia-park', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (433, 'ATTRACTION', N'Ghềnh Đá & Rạn Nam Ô', N'Bãi đá rêu xanh hoang sơ bên làng nghề nước mắm Nam Ô hơn trăm năm tuổi, điểm đón bình minh tuyệt đẹp phía Bắc vịnh Đà Nẵng.', N'Làng Nam Ô, Hòa Hiệp Nam', 5, 16.1194, 108.1338, '02363777111', 'https://danangfantasticity.com/ran-nam-o', NULL, 5, 1, 2336, N'Vẻ đẹp hoang sơ', 'ACTIVE', NULL, '2026-11-27 15:38:55.996', '2026-12-01 12:39:39.329', N'https://dananggo.vn/diem-den/ran-nam-o', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (434, 'ATTRACTION', N'Công Viên APEC Đà Nẵng', N'Công trình kiến trúc mái vòm cánh diều khổng lồ bên bờ sông Hàn, không gian triển lãm văn hóa và điểm check-in hiện đại bậc nhất trung tâm thành phố.', N'Đường 2 Tháng 9, Bình Hiên', 1, 16.0589, 108.2241, '02363822111', 'https://danangfantasticity.com/cong-vien-apec', NULL, 0, 0, 3900, N'Check-in kiến trúc', 'ACTIVE', NULL, '2026-11-27 15:38:56.016', '2026-12-01 12:07:38.518', N'https://dananggo.vn/diem-den/cong-vien-apec', NULL, NULL, NULL);
INSERT INTO [dbo].[places] ([place_id], [place_type], [name], [description], [address], [district_id], [latitude], [longitude], [phone], [website], [partner_id], [avg_rating], [review_count], [view_count], [promo_label], [status], [verified_at], [created_at], [updated_at], [booking_url], [reference_key], [reference_source_url], [reference_checked_at]) VALUES (435, 'ATTRACTION', N'Chùa Pháp Lâm Trung Tâm Đà Nẵng', N'Ngôi cổ tự thanh tịnh tọa lạc ngay giữa phố Ông Ích Khiêm sầm uất với kiến trúc Á Đông trang nghiêm và tượng Phật Thích Ca uy nghi.', N'574 Ông Ích Khiêm, Nam Dương', 1, 16.0652, 108.2158, '02363825444', 'https://chuaphaplam.dananggo.vn', NULL, 0, 0, 1750, N'Chốn tâm linh thanh tịnh', 'ACTIVE', NULL, '2026-11-27 15:38:56.033', '2026-12-01 12:07:38.518', N'https://dananggo.vn/diem-den/chua-phap-lam', NULL, NULL, NULL);
GO
SET IDENTITY_INSERT [dbo].[places] OFF;
GO

/****** Data for Table [dbo].[accommodations] (34 rows) ******/
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (370, 'ACCOMMODATION', 'RESORT', 5, '14:00:00', '11:00:00', NULL, NULL);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (371, 'ACCOMMODATION', 'HOTEL', NULL, '15:00:00', '12:00:00', NULL, NULL);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (372, 'ACCOMMODATION', 'RESORT', NULL, NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (373, 'ACCOMMODATION', 'HOTEL', 4, NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (374, 'ACCOMMODATION', 'HOTEL', 4, NULL, NULL, NULL, NULL);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (377, 'ACCOMMODATION', 'RESORT', 5, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (378, 'ACCOMMODATION', 'RESORT', 5, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (379, 'ACCOMMODATION', 'RESORT', 5, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (380, 'ACCOMMODATION', 'HOSTEL', 2, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (381, 'ACCOMMODATION', 'HOSTEL', 2, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (382, 'ACCOMMODATION', 'HOSTEL', 2, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (383, 'ACCOMMODATION', 'HOMESTAY', 3, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (384, 'ACCOMMODATION', 'HOMESTAY', 3, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (385, 'ACCOMMODATION', 'HOMESTAY', 4, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (386, 'ACCOMMODATION', 'APARTMENT', 3, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (387, 'ACCOMMODATION', 'APARTMENT', 4, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (388, 'ACCOMMODATION', 'APARTMENT', 4, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (389, 'ACCOMMODATION', 'HOTEL', 4, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (390, 'ACCOMMODATION', 'HOTEL', 4, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (391, 'ACCOMMODATION', 'HOTEL', 4, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (414, 'ACCOMMODATION', 'HOMESTAY', 3, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (415, 'ACCOMMODATION', 'HOMESTAY', 4, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (416, 'ACCOMMODATION', 'HOMESTAY', 3, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (417, 'ACCOMMODATION', 'HOMESTAY', 3, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (418, 'ACCOMMODATION', 'HOMESTAY', 5, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (419, 'ACCOMMODATION', 'HOMESTAY', 2, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (420, 'ACCOMMODATION', 'HOMESTAY', 3, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (421, 'ACCOMMODATION', 'HOMESTAY', 4, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (422, 'ACCOMMODATION', 'HOMESTAY', 4, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (423, 'ACCOMMODATION', 'HOTEL', 5, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (424, 'ACCOMMODATION', 'APARTMENT', 4, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (425, 'ACCOMMODATION', 'RESORT', 4, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (426, 'ACCOMMODATION', 'HOSTEL', 1, '14:00:00', '12:00:00', 1, 1);
INSERT INTO [dbo].[accommodations] ([place_id], [place_type], [accommodation_type], [star_rating], [check_in_time], [check_out_time], [accepts_cash], [accepts_bank_transfer]) VALUES (427, 'ACCOMMODATION', 'HOTEL', 3, '14:00:00', '12:00:00', 1, 1);
GO

/****** Data for Table [dbo].[room_types] (69 rows) ******/
SET IDENTITY_INSERT [dbo].[room_types] ON;
GO
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (43, 377, N'[Mẫu] Phòng đôi', 2, 2500000, NULL, 'ACTIVE', NULL, 8);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (44, 377, N'[Mẫu] Phòng gia đình', 4, 3750000, NULL, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (45, 378, N'[Mẫu] Phòng đôi', 2, 2200000, NULL, 'ACTIVE', NULL, 8);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (46, 378, N'[Mẫu] Phòng gia đình', 4, 3300000, NULL, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (47, 379, N'[Mẫu] Phòng đôi', 2, 1900000, NULL, 'ACTIVE', NULL, 8);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (48, 379, N'[Mẫu] Phòng gia đình', 4, 2850000, NULL, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (49, 380, N'[Mẫu] Phòng đôi', 2, 180000, NULL, 'ACTIVE', NULL, 8);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (50, 380, N'[Mẫu] Phòng gia đình', 4, 270000, NULL, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (51, 381, N'[Mẫu] Phòng đôi', 2, 200000, NULL, 'ACTIVE', NULL, 8);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (52, 381, N'[Mẫu] Phòng gia đình', 4, 300000, NULL, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (53, 382, N'[Mẫu] Phòng đôi', 2, 220000, NULL, 'ACTIVE', NULL, 8);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (54, 382, N'[Mẫu] Phòng gia đình', 4, 330000, NULL, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (55, 383, N'[Mẫu] Phòng đôi', 2, 350000, NULL, 'ACTIVE', NULL, 8);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (56, 383, N'[Mẫu] Phòng gia đình', 4, 525000, NULL, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (57, 384, N'[Mẫu] Phòng đôi', 2, 400000, NULL, 'ACTIVE', NULL, 8);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (58, 384, N'[Mẫu] Phòng gia đình', 4, 600000, NULL, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (59, 385, N'[Mẫu] Phòng đôi', 2, 450000, NULL, 'ACTIVE', NULL, 8);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (60, 385, N'[Mẫu] Phòng gia đình', 4, 675000, NULL, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (61, 386, N'[Mẫu] Phòng đôi', 2, 700000, NULL, 'ACTIVE', NULL, 8);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (62, 386, N'[Mẫu] Phòng gia đình', 4, 1050000, NULL, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (63, 387, N'[Mẫu] Phòng đôi', 2, 850000, NULL, 'ACTIVE', NULL, 8);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (64, 387, N'[Mẫu] Phòng gia đình', 4, 1275000, NULL, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (65, 388, N'[Mẫu] Phòng đôi', 2, 950000, NULL, 'ACTIVE', NULL, 8);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (66, 388, N'[Mẫu] Phòng gia đình', 4, 1425000, NULL, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (67, 389, N'[Mẫu] Phòng đôi', 2, 600000, NULL, 'ACTIVE', NULL, 8);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (68, 389, N'[Mẫu] Phòng gia đình', 4, 900000, NULL, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (69, 390, N'[Mẫu] Phòng đôi', 2, 750000, NULL, 'ACTIVE', NULL, 8);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (70, 390, N'[Mẫu] Phòng gia đình', 4, 1125000, NULL, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (71, 391, N'[Mẫu] Phòng đôi', 2, 500000, NULL, 'ACTIVE', NULL, 8);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (72, 391, N'[Mẫu] Phòng gia đình', 4, 750000, NULL, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (73, 414, N'Phòng Đơn Cozy Garden', 2, 280000, 350000, 'ACTIVE', NULL, 5);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (74, 414, N'Phòng Đôi Ban Công Gió Biển', 2, 420000, 520000, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (75, 414, N'Phòng Gia Đình Studio Có Bếp', 4, 650000, 800000, 'ACTIVE', NULL, 3);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (76, 415, N'Phòng Indochine Standard', 2, 380000, 460000, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (77, 415, N'Phòng Deluxe Ban Công Sông Hàn', 2, 550000, 680000, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (78, 415, N'Suite Gia Đình Indochine Loft', 4, 850000, 1050000, 'ACTIVE', NULL, 2);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (79, 416, N'Phòng Sea Breeze Đôi Tiết Kiệm', 2, 320000, 400000, 'ACTIVE', NULL, 6);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (80, 416, N'Phòng Superior Cửa Sổ Lớn', 2, 480000, 590000, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (81, 416, N'Phòng Nhóm Bạn 4 Người', 4, 720000, 880000, 'ACTIVE', NULL, 3);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (82, 417, N'Bungalow Tre Hướng Suối', 2, 250000, 320000, 'ACTIVE', NULL, 5);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (83, 417, N'Bungalow Đồi Thông Riêng Tư', 2, 390000, 490000, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (84, 417, N'Nhà Sàn Gia Đình Eco', 6, 650000, 820000, 'ACTIVE', NULL, 2);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (85, 418, N'Phòng Deluxe Pool Access', 2, 480000, 600000, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (86, 418, N'Suite Ban Công Bồn Tắm Nằm', 2, 680000, 850000, 'ACTIVE', NULL, 3);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (87, 418, N'Penthouse Homestay 2 Phòng Ngủ', 4, 1150000, 1400000, 'ACTIVE', NULL, 2);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (88, 419, N'Phòng Đơn Phượt Thủ Tiết Kiệm', 2, 200000, 260000, 'ACTIVE', NULL, 6);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (89, 419, N'Phòng Đôi Hướng Vịnh Đà Nẵng', 2, 320000, 400000, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (90, 419, N'Phòng Nhóm 4 Khách Ven Biển', 4, 490000, 600000, 'ACTIVE', NULL, 3);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (91, 420, N'Phòng Garden View Tiêu Chuẩn', 2, 260000, 330000, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (92, 420, N'Phòng Deluxe Hiền Hòa Ven Sông', 2, 390000, 480000, 'ACTIVE', NULL, 3);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (93, 420, N'Phòng Gia Đình Sân Vườn', 4, 580000, 720000, 'ACTIVE', NULL, 2);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (94, 421, N'Phòng Boho Sunlit Studio', 2, 340000, 420000, 'ACTIVE', NULL, 5);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (95, 421, N'Phòng Boho Ocean Balcony', 2, 520000, 650000, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (96, 422, N'Phòng Zen Lotus', 2, 420000, 520000, 'ACTIVE', NULL, 4);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (97, 422, N'Villa Homestay Sân Vườn Riêng', 4, 890000, 1100000, 'ACTIVE', NULL, 2);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (98, 423, N'Superior River View', 2, 1650000, 2100000, 'ACTIVE', NULL, 15);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (99, 423, N'Executive Panoramic Suite', 2, 2600000, 3200000, 'ACTIVE', NULL, 8);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (100, 423, N'Căn Hộ Dịch Vụ 2 Phòng Ngủ Novotel', 4, 3800000, 4500000, 'ACTIVE', NULL, 5);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (101, 424, N'Light Studio Apartment', 2, 950000, 1200000, 'ACTIVE', NULL, 12);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (102, 424, N'Delight Ocean View 1-Bedroom', 2, 1450000, 1800000, 'ACTIVE', NULL, 10);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (103, 424, N'Highlight Family 2-Bedroom Suite', 6, 2200000, 2750000, 'ACTIVE', NULL, 6);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (104, 425, N'Standard French Village Room', 2, 1550000, 1950000, 'ACTIVE', NULL, 15);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (105, 425, N'Deluxe Mountain Cloud View', 2, 2100000, 2600000, 'ACTIVE', NULL, 10);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (106, 425, N'Family Bunk Suite Làng Pháp', 4, 2850000, 3400000, 'ACTIVE', NULL, 6);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (107, 426, N'Giường Dorm Capsule Riêng Tư', 1, 150000, 200000, 'ACTIVE', NULL, 16);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (108, 426, N'Phòng Đôi Riêng Backpacker', 2, 290000, 360000, 'ACTIVE', NULL, 5);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (109, 427, N'Standard City View', 2, 380000, 480000, 'ACTIVE', NULL, 12);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (110, 427, N'Deluxe Twin Room', 2, 520000, 650000, 'ACTIVE', NULL, 10);
INSERT INTO [dbo].[room_types] ([room_type_id], [place_id], [name], [capacity], [price_per_night], [original_price], [status], [updated_at], [room_count]) VALUES (111, 427, N'Family Triple Suite', 4, 750000, 920000, 'ACTIVE', NULL, 6);
GO
SET IDENTITY_INSERT [dbo].[room_types] OFF;
GO

/****** Data for Table [dbo].[accommodation_amenities] (148 rows) ******/
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (377, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (377, 2);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (377, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (377, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (377, 5);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (377, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (377, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (378, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (378, 2);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (378, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (378, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (378, 5);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (378, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (378, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (379, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (379, 2);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (379, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (379, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (379, 5);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (379, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (379, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (380, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (380, 2);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (380, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (380, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (380, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (381, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (381, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (381, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (382, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (382, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (382, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (382, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (383, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (383, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (383, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (383, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (384, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (384, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (384, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (384, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (385, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (385, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (385, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (385, 5);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (385, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (386, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (386, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (386, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (386, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (386, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (387, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (387, 2);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (387, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (387, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (387, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (388, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (388, 2);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (388, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (388, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (388, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (388, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (389, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (389, 2);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (389, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (389, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (389, 5);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (389, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (389, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (390, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (390, 2);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (390, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (390, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (390, 5);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (390, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (390, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (391, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (391, 2);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (391, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (391, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (391, 5);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (391, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (391, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (414, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (414, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (414, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (414, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (415, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (415, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (415, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (415, 5);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (416, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (416, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (416, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (416, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (417, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (417, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (417, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (417, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (418, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (418, 2);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (418, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (418, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (418, 5);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (418, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (419, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (419, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (419, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (419, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (420, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (420, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (420, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (420, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (421, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (421, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (421, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (421, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (422, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (422, 2);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (422, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (422, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (422, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (422, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (423, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (423, 2);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (423, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (423, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (423, 5);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (423, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (424, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (424, 2);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (424, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (424, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (424, 6);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (424, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (425, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (425, 2);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (425, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (425, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (426, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (426, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (426, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (426, 7);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (427, 1);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (427, 3);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (427, 4);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (427, 5);
INSERT INTO [dbo].[accommodation_amenities] ([place_id], [amenity_id]) VALUES (427, 6);
GO

/****** Data for Table [dbo].[restaurants] (21 rows) ******/
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (1, 'RESTAURANT', 1, 45000, 500000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (2, 'RESTAURANT', 2, 45000, 65000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (3, 'RESTAURANT', 4, 50000, 65000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (4, 'RESTAURANT', 5, 45000, 60000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (7, 'RESTAURANT', 5, 35000, 60000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (92, 'RESTAURANT', 2, 60000, 75000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (93, 'RESTAURANT', 5, 45000, 65000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (94, 'RESTAURANT', 8, 35000, 95000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (95, 'RESTAURANT', 6, 35000, 50000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (96, 'RESTAURANT', 1, 70000, 195000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (403, 'RESTAURANT', 3, 95000, 250000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (404, 'RESTAURANT', 3, 30000, 150000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (405, 'RESTAURANT', 7, 15000, 45000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (406, 'RESTAURANT', 7, 25000, 55000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (407, 'RESTAURANT', 9, 25000, 35000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (408, 'RESTAURANT', 9, 20000, 45000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (409, 'RESTAURANT', 10, 39000, 49000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (410, 'RESTAURANT', 10, 59000, 75000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (411, 'RESTAURANT', 8, 65000, 115000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (412, 'RESTAURANT', 8, 95000, 135000);
INSERT INTO [dbo].[restaurants] ([place_id], [place_type], [cuisine_id], [price_min], [price_max]) VALUES (413, 'RESTAURANT', 8, 55000, 160000);
GO

/****** Data for Table [dbo].[menu_items] (92 rows) ******/
SET IDENTITY_INSERT [dbo].[menu_items] ON;
GO
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (18, 1, N'Mực Một Nắng Nướng Sa Tế', N'Mực tươi nướng sốt sa tế cay nồng thơm lừng', 180000, 1, NULL, '2026-10-17 03:45:41.676');
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (19, 1, N'Tôm Hùm Nướng Bơ Tỏi', N'Tôm hùm bông hảo hạng nướng bơ tỏi béo ngậy', 350000, 1, NULL, '2026-10-17 03:45:41.706');
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (20, 1, N'Cua Huỳnh Đế Hấp Sả', N'Cua hoàng gia thịt chắc ngọt tự nhiên', 500000, 1, NULL, '2026-10-17 03:45:41.716');
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (21, 1, N'Mực Một Nắng Nướng Sa Tế', N'Mực tươi nướng sốt sa tế cay nồng thơm lừng', 180000, 1, NULL, '2026-10-17 03:46:47.893');
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (22, 1, N'Tôm Hùm Nướng Bơ Tỏi', N'Tôm hùm bông hảo hạng nướng bơ tỏi béo ngậy', 350000, 1, NULL, '2026-10-17 03:46:47.906');
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (23, 1, N'Cua Huỳnh Đế Hấp Sả', N'Cua hoàng gia thịt chắc ngọt tự nhiên', 500000, 1, NULL, '2026-10-17 03:46:47.913');
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (27, 1, N'Mì Quảng Gà Ta Đặc Biệt', N'Thịt gà thả vườn thơm ngon đậm đà', 45000, 1, NULL, '2026-10-17 11:21:12.710');
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (28, 1, N'Mì Quảng Gà Ta Đặc Biệt', N'Thịt gà thả vườn thơm ngon đậm đà', 45000, 1, NULL, '2026-10-17 11:22:11.013');
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (59, 1, N'Tôm Hùm Bông Nướng Bơ Tỏi', N'Tôm hùm bông tươi sống nướng sốt bơ tỏi thơm lừng, thịt tôm ngọt dai, béo ngậy.', 350000, 1, 'https://images.unsplash.com/photo-1559847844-5315695dadae?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (60, 1, N'Cua Huỳnh Đế Hấp Sả Gừng', N'Cua huỳnh đế thượng hạng thịt chắc nịch hấp cùng sả cây và gừng non, chấm muối tiêu chanh.', 280000, 1, 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (61, 1, N'Mực Trứng Hấp Hành Gừng', N'Mực cơm đầy trứng hấp vừa chín tới giòn sần sật, giữ trọn vị ngọt tự nhiên của biển cả.', 150000, 1, 'https://images.unsplash.com/photo-1544025162-d76694265947?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (62, 1, N'Sò Điệp Nướng Mỡ Hành Đậu Phộng', N'Sò điệp cùi dày nướng mỡ hành thơm nức mũi rắc đậu phộng rang giòn rụm.', 95000, 1, 'https://images.unsplash.com/photo-1579631542720-3a87824fff86?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (63, 92, N'Bánh Xèo Tôm Thịt Đặc Biệt', N'Bánh xèo vỏ giòn rụm, nhân tôm đất tươi sống, thịt ba chỉ và giá đỗ tươi giòn.', 65000, 1, 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (64, 92, N'Nem Lụi Nướng Than Hoa', N'Nem lụi xiên sả nướng trên than hồng thơm lừng, cuộn bánh tráng và rau rừng thanh mát.', 60000, 1, 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (65, 92, N'Bò Cuộn Lá Lốt Nướng', N'Bò băm tẩm ướp tiêu rừng cuộn lá lốt nướng xém cạnh thơm phức chấm tương gan ngậy bùi.', 75000, 1, 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (66, 93, N'Mì Quảng Tôm Thịt Trứng Cút', N'Mì Quảng sợi mềm dai, tôm đồng rim mặn ngọt, thịt ba chỉ đậm vị và trứng cút bùi ngậy.', 45000, 1, 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (67, 93, N'Mì Quảng Ếch Đồng Thố Đất', N'Ếch đồng tươi om sả nghệ trong thố đất nghi ngút khói, ăn kèm sợi mì vàng ươm.', 55000, 1, 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (68, 93, N'Mì Quảng Gà Ta Rút Xương', N'Gà ta thả vườn thịt chắc ngọt rim nước mắm cốt nhĩ đậm đà đúng chất Quảng Nam - Đà Nẵng.', 50000, 1, 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (69, 94, N'Cơm Niêu Cháy Giòn Rụm', N'Cơm nấu niêu đất cổ truyền, lớp cháy đáy vàng ươm giòn tan rưới mỡ hành thơm nức.', 35000, 1, 'https://images.unsplash.com/photo-1543353071-873f17a7a088?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (70, 94, N'Cá Bống Sông Trà Kho Tộ', N'Cá bống tươi kho tộ đất đẫm tiêu rừng, nước sốt sánh kẹo cay nồng ăn cùng cơm nóng.', 95000, 1, 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (71, 94, N'Canh Cua Đồng Nấu Rau Mồng Tơi Mướp Hương', N'Canh cua đồng giã tay nhiều gạch ngọt mát tự nhiên giải nhiệt ngày hè biển.', 60000, 1, 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (72, 95, N'Bún Chả Cá Thu Đặc Biệt', N'Tô bún đầy đặn miếng chả cá thu chiên và hấp dai giòn, nước dùng trong ngọt thanh.', 45000, 1, 'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (73, 95, N'Bún Cá Ngừ Đại Dương', N'Cá ngừ tươi cắt khúc kho đậm đà thơm ngát hương dứa và cà chua ăn kèm ớt xanh giòn rụm.', 40000, 1, 'https://images.unsplash.com/photo-1612927601601-6638404737ce?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (74, 96, N'Chip Chip Hấp Sả Ớt', N'Nghêu chip chip Đà Nẵng béo múp hấp sả ớt nước ngọt lịm cay ấm nồng.', 70000, 1, 'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (75, 96, N'Mực Lá Nướng Sa Tế', N'Mực lá dày mình ướp sa tế tôm cay nồng nướng than hoa vàng rộm xèo xèo.', 180000, 1, 'https://images.unsplash.com/photo-1559847844-5315695dadae?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (154, 1, N'Cháo Hải Sản Hào Sữa', N'Cháo gạo rang nấu cùng hào sữa tươi, tôm sú và nấm rơm ngọt thanh ấm bụng.', 85000, 1, 'https://images.unsplash.com/photo-1547592166-23ac45744acd?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (155, 2, N'Bánh Xèo Tôm Đất Chảo Gang', N'Bánh xèo vàng giòn rụm nhân tôm đất sông Hàn, thịt heo ba chỉ và giá đỗ tươi.', 50000, 1, 'https://images.unsplash.com/photo-1565299585323-38d6b0865b47?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (156, 2, N'Bánh Xèo Hải Sản Mực Tôm', N'Bánh xèo nhân mực tươi cắt khoanh và tôm sú bóc vỏ kèm nấm kim châm giòn ngọt.', 65000, 1, 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (157, 2, N'Nem Lụi Nướng Sả Cây (Phần 5 cây)', N'Thịt heo quết dẻo bọc sả cây nướng than hồng thơm lừng, cuốn bánh tráng rau sống.', 55000, 1, 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (158, 2, N'Ram Bắp Giòn Xứ Quảng', N'Ram cuốn bắp non bào mỏng chiên giòn tan, chấm tương gan đậu phộng đậm đà.', 45000, 1, 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (159, 3, N'Cao Lầu Xá Xíu Hội An Truyền Thống', N'Sợi cao lầu vàng ươm dai giòn, thịt xá xíu rim mềm thơm, da heo chiên giòn và rau Trà Quế.', 50000, 1, 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (160, 3, N'Cao Lầu Đặc Biệt Full Topping', N'Cao lầu gấp đôi thịt xá xíu, tôm rim, trứng lòng đào và bánh đa nướng giòn.', 65000, 1, 'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (161, 3, N'Hoành Thánh Chiên Giòn Sốt Chua Ngọt', N'Hoành thánh chiên vàng giòn rưới sốt cà chua dứa tôm thịt đậm vị Hội An.', 60000, 1, 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (162, 3, N'Bánh Bao Bánh Vạc Hoa Hồng Trắng', N'Đặc sản bánh vạc nhân tôm thịt nấm mèo hấp trong suốt chấm nước mắm ớt xanh.', 55000, 1, 'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (163, 4, N'Mì Hoành Thánh Xá Xíu Nước', N'Mì trứng tươi dai mềm, viên hoành thánh nhân tôm thịt đầy đặn và nước dùng xương hầm trong vắt.', 45000, 1, 'https://images.unsplash.com/photo-1555126634-323283e090fa?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (164, 4, N'Mì Khô Trộn Sốt Dầu Hào Xá Xíu', N'Mì khô trộn sốt dầu hào gia truyền kèm chén súp hoành thánh nóng hổi.', 55000, 1, 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (165, 4, N'Sủi Cảo Tôm Tươi Hấp Nước Dùng', N'Sủi cảo nhân tôm sú nguyên con giòn sần sật nấu cùng cải ngọt và nấm đông cô.', 60000, 1, 'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (166, 4, N'Mì Quảng Gà Xá Xíu Giao Thoa', N'Sự kết hợp độc đáo giữa sợi mì Quảng và thịt xá xíu rim mật ong thơm lừng.', 50000, 1, 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (167, 7, N'Mì Quảng Sườn Non Tôm Trứng', N'Sườn non hầm mềm thấm vị, tôm đất rim đỏ au và trứng gà ta béo bùi.', 45000, 1, 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (168, 7, N'Mì Quảng Cá Lóc Đồng', N'Cá lóc đồng phi lê ướp nghệ tươi rim săn chắc, nước nhưn thơm nồng hương củ nén.', 50000, 1, 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (169, 7, N'Mì Quảng Đặc Biệt Thập Cẩm', N'Tô lớn đầy đủ gà ta, tôm, thịt ba chỉ, chả lụa và bánh tráng mè nướng.', 60000, 1, 'https://images.unsplash.com/photo-1555126634-323283e090fa?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (170, 7, N'Bánh Bèo Chén Nhân Tôm Cháy', N'Mâm 10 chén bánh bèo bột gạo mềm mịn rắc tôm cháy, tóp mỡ và mỡ hành.', 35000, 1, 'https://images.unsplash.com/photo-1565299507177-b0ac66763828?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (171, 92, N'Thịt Heo Xiên Nướng Mè', N'Thịt nạc vai ướp sả mật ong và mè rang nướng than hồng mềm ngọt.', 65000, 1, 'https://images.unsplash.com/photo-1544025162-d76694265947?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (172, 93, N'Bánh Tráng Thịt Heo Nhỏ', N'Đĩa thịt heo hai đầu da luộc khéo cuốn cùng rau sống và mắm nêm dứa cay nồng.', 65000, 1, 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (173, 94, N'Thịt Ba Chỉ Luộc Chấm Mắm Tôm Chua', N'Thịt heo ba chỉ rút sườn luộc mềm ngọt ăn kèm cà pháo giòn và tôm chua Huế.', 85000, 1, 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (174, 95, N'Bún Riêu Chả Cá Thác Lác', N'Sự hòa quyện giữa riêu cua béo ngậy và chả cá thác lác quết thì là dai sần sật.', 50000, 1, 'https://images.unsplash.com/photo-1555126634-323283e090fa?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (175, 95, N'Chả Cá Thu Tươi Cắt Lát (Đĩa thêm)', N'Chả cá thu nguyên chất 100% hấp nóng chấm tương ớt rim Đà Nẵng.', 35000, 1, 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (176, 96, N'Tôm Sú Rang Muối Hồng Kông', N'Tôm sú biển vỏ giòn rụm áo lớp muối tỏi ớt thơm nồng cực bắt vị.', 195000, 1, 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (177, 96, N'Ốc Hương Xào Bơ Tỏi Bánh Mì', N'Ốc hương size lớn xào sốt bơ tỏi béo ngậy chấm kèm bánh mì nóng giòn.', 165000, 1, 'https://images.unsplash.com/photo-1579631542720-3a87824fff86?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (178, 403, N'Lẩu Cá Cu Nấu Măng Chua (Nồi 2-3 người)', N'Cá cu biển thịt trắng ngọt chắc nấu cùng măng chua, cà chua, dứa và rau ngổ thơm lừng.', 220000, 1, 'https://images.unsplash.com/photo-1547592166-23ac45744acd?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (179, 403, N'Lẩu Cá Bớp Nấu Lá Giang', N'Cá bớp tươi cắt khoanh dày béo mềm hòa quyện vị chua dịu tự nhiên của lá giang rừng.', 250000, 1, 'https://images.unsplash.com/photo-1559847844-5315695dadae?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (180, 403, N'Cá Cu Nướng Muối Ớt Xanh', N'Cá cu tươi khứa mình nướng than hoa chấm muối ớt xiêm xanh cay nồng.', 145000, 1, 'https://images.unsplash.com/photo-1544025162-d76694265947?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (181, 403, N'Gỏi Cá Trích Rong Biển Sơn Trà', N'Cá trích tươi trộn thính gạo, hành tây, đậu phộng và rong biển giòn mát.', 95000, 1, 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (182, 404, N'Lẩu Cá Đuối Măng Chua Cay', N'Cá đuối tươi sụn mềm giòn nấu măng chua, bắp chuối bào và rau muống chẻ.', 150000, 1, 'https://images.unsplash.com/photo-1547592166-23ac45744acd?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (183, 404, N'Gỏi Cá Nam Ô Gia Truyền', N'Đặc sản gỏi cá trích làng chài Nam Ô cuốn bánh tráng, rau rừng và nước chấm mè đậu phộng.', 110000, 1, 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (184, 404, N'Cá Đuối Nướng Nghệ Tươi', N'Cá đuối ướp nghệ và sả băm nướng trên lá chuối thơm nức mũi.', 120000, 1, 'https://images.unsplash.com/photo-1544025162-d76694265947?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (185, 404, N'Bún Tươi & Rau Rừng Ăn Lẩu', N'Phần bún tươi cùng rổ rau chuối, kèo nèo, rau muống ăn kèm lẩu cá.', 30000, 1, 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (186, 405, N'Bánh Canh Cá Nướng Chả Trứng Cút', N'Tô bánh canh bột gạo nóng hổi với cá ngừ nướng xé thơm lừng, chả cá và trứng cút.', 30000, 1, 'https://images.unsplash.com/photo-1555126634-323283e090fa?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (187, 405, N'Bánh Canh Ghẹ Sữa Tươi', N'Nước dùng sánh ngọt ninh từ ghẹ sữa biển Sơn Trà, ăn kèm chả cua và hành phi.', 45000, 1, 'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (188, 405, N'Bánh Canh Giò Heo Chả Cá', N'Giò heo rút xương hầm mềm béo ngậy kết hợp sợi bánh canh bột lọc trong veo.', 40000, 1, 'https://images.unsplash.com/photo-1612927601601-6638404737ce?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (189, 405, N'Bánh Quẩy Giòn Chấm Nước Bánh Canh', N'Đĩa quẩy nóng giòn tan ăn kèm bánh canh ruộng chuẩn vị người Đà Nẵng.', 15000, 1, 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (190, 406, N'Bánh Canh Cá Lóc Phi Lê Đặc Biệt', N'Sợi bánh canh bột gạo xắt tay, cá lóc đồng um củ nén thơm nức và lòng cá giòn béo.', 45000, 1, 'https://images.unsplash.com/photo-1612927601601-6638404737ce?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (191, 406, N'Bánh Canh Đầu Cá Lóc Đồng', N'Đầu cá lóc đồng tươi béo ngậy hầm mềm trong nước dùng ngọt thanh.', 55000, 1, 'https://images.unsplash.com/photo-1555126634-323283e090fa?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (192, 406, N'Bánh Canh Bột Lọc Chả Cua', N'Viên chả cua đồng tươi hồng hào ngọt lịm nấu cùng bánh canh bột lọc dai trong.', 45000, 1, 'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (193, 406, N'Nem Chua & Chả Bò Cây Nhỏ', N'Nem chua và chả bò Đà Nẵng ăn kèm bánh canh tăng thêm vị chua cay hấp dẫn.', 25000, 1, 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (194, 407, N'Chè Thái Sầu Riêng Đặc Biệt', N'Chè Thái mít tươi, thạch lá dứa, hạt đác rim kết hợp múi sầu riêng béo ngậy thơm lừng.', 35000, 1, 'https://images.unsplash.com/photo-1488477181946-6428a0291777?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (195, 407, N'Tàu Hũ Đá Sầu Riêng Cốt Dừa', N'Tàu hũ non mềm mịn như lụa rưới nước cốt dừa sánh béo và sốt sầu riêng nguyên chất.', 30000, 1, 'https://images.unsplash.com/photo-1551024709-8f23befc6f87?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (196, 407, N'Chè Khúc Bạch Hạnh Nhân Nhãn Lồng', N'Khúc bạch phô mai béo mịn ăn kèm nhãn lồng tươi giòn và hạnh nhân lát rang vàng.', 35000, 1, 'https://images.unsplash.com/photo-1563805042-7684c019e1cb?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (197, 407, N'Dừa Dầm Sữa Tươi Trân Châu', N'Cơm dừa non bào sợi dầm sữa dừa mát lạnh kèm thạch dừa giòn sần sật.', 30000, 1, 'https://images.unsplash.com/photo-1579954115545-a95591f28bfc?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (198, 407, N'Flan Phô Mai Caramel Nhà Làm', N'Đĩa 2 bánh flan trứng sữa mềm mịn thơm lừng sốt cà phê caramel đắng nhẹ.', 25000, 1, 'https://images.unsplash.com/photo-1551024601-bec78aea704b?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (199, 408, N'Bánh Tráng Kẹp Pate Trứng Ốp La', N'Bánh tráng kẹp pate gan béo bùi và trứng gà nướng giòn chấm sốt bò khô cay ngọt.', 25000, 1, 'https://images.unsplash.com/photo-1565299507177-b0ac66763828?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (200, 408, N'Ốc Hút Xào Sả Ớt Dừa Tươi', N'Đĩa ốc gạo và ốc đắng xào sả ớt nước dừa tươi vừa cay vừa ngọt béo.', 45000, 1, 'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (201, 408, N'Mít Trộn Da Heo Đậu Phộng', N'Mít non luộc xé trộn da heo giòn, rau răm, hành phi và nước mắm chua ngọt.', 30000, 1, 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (202, 408, N'Yaourt Muối & Nước Mơ Đá', N'Combo hũ sữa chua dẻo chấm muối tinh khiết kèm ly nước mơ ngâm mát lạnh.', 20000, 1, 'https://images.unsplash.com/photo-1488477181946-6428a0291777?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (203, 409, N'Cà Phê Muối Kem Béo Đặc Biệt', N'Cà phê phin đậm đà phủ lớp kem muối mặn ngọt sánh mịn thơm nức.', 39000, 1, 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (204, 409, N'Cà Phê Cốt Dừa Đá Xay', N'Sữa dừa non xay tuyết mịn màng hòa quyện espresso nguyên chất và dừa khô giòn.', 49000, 1, 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (205, 409, N'Trà Đào Cam Sả Nhiệt Đới', N'Trà đen ủ lạnh pha cam vàng, sả tươi và những miếng đào ngâm giòn ngọt.', 45000, 1, 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (206, 409, N'Bánh Sừng Bò Croissant Bơ Pháp Trứng Muối', N'Bánh croissant ngàn lớp nướng mới mỗi sáng nhân sốt kim sa trứng muối tan chảy.', 45000, 1, 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (207, 410, N'Cold Brew Cam Quế Mật Ong Rừng', N'Cà phê ủ lạnh 18 giờ kết hợp nước cam tươi và mật ong rừng Sơn Trà thanh mát.', 65000, 1, 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (208, 410, N'Sinh Tố Xoài Dừa Nhiệt Đới', N'Xoài cát chín mọng xay cùng kem cốt dừa non mát lạnh ngày nắng biển.', 69000, 1, 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (209, 410, N'Trà Hoa Đậu Biếc Macchiato', N'Trà hoa đậu biếc xanh biếc như màu biển Sơn Trà phủ lớp kem phô mai mặn béo.', 59000, 1, 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (210, 410, N'Bánh Tiramisu Cà Phê Ý', N'Bánh tiramisu mềm ẩm lớp phô mai mascarpone béo mịn rắc bột cacao nguyên chất.', 75000, 1, 'https://images.unsplash.com/photo-1551024601-bec78aea704b?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (211, 411, N'Bánh Tráng Cuốn Thịt Heo Hai Đầu Da', N'Thịt heo hấp giữ trọn độ ngọt và hai đầu da giòn sần sật, cuốn bánh tráng Đại Lộc và mắm nêm.', 115000, 1, 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (212, 411, N'Bún Mắm Nêm Thịt Heo Quay Giòn Bì', N'Tô bún mắm nêm thơm nồng ăn kèm thịt heo quay da nổ giòn rụm và mít non.', 65000, 1, 'https://images.unsplash.com/photo-1555126634-323283e090fa?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (213, 411, N'Bánh Bèo Nậm Lọc Xứ Quảng', N'Mâm bánh bèo, bánh nậm, bánh bột lọc nhân tôm thịt gói lá chuối truyền thống.', 75000, 1, 'https://images.unsplash.com/photo-1565299507177-b0ac66763828?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (214, 411, N'Chả Bò Đà Nẵng Đặc Biệt (Đĩa 300g)', N'Chả bò đùi 100% hồng hào giòn dai thơm nồng mùi tiêu đen và lá chuối.', 110000, 1, 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (215, 412, N'Bê Thui Cầu Mống Cuốn Rau Rừng', N'Thịt bê tơ thui rơm thái lát mỏng cuốn bánh tráng, khế chua, chuối chát và mắm cái.', 135000, 1, 'https://images.unsplash.com/photo-1544025162-d76694265947?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (216, 412, N'Lòng Bê & Xáo Bê Hầm Đậu Phộng', N'Tô xáo bê hầm xương và đậu phộng béo bùi ăn kèm bánh tráng nướng.', 95000, 1, 'https://images.unsplash.com/photo-1547592166-23ac45744acd?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (217, 412, N'Bê Xào Sả Ớt Lá Chanh', N'Thịt bê tươi xào lửa lớn cùng sả ớt và lá chanh thơm dậy mùi.', 125000, 1, 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (218, 413, N'Gà Đồi Nướng Than Hoa Cơm Lam (Nửa con)', N'Gà đồi thả vườn da giòn vàng óng ăn kèm 2 ống cơm lam nướng thơm mùi tre non và muối đậu.', 160000, 1, 'https://images.unsplash.com/photo-1598515214211-89d3c73ae83b?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (219, 413, N'Cá Suối Chiên Giòn Cuốn Lá Lốt', N'Cá niên suối Hòa Bắc chiên giòn nguyên con chấm mắm me chua ngọt.', 95000, 1, 'https://images.unsplash.com/photo-1544025162-d76694265947?w=800&q=80', NULL);
INSERT INTO [dbo].[menu_items] ([menu_item_id], [place_id], [name], [description], [price], [is_available], [image_url], [updated_at]) VALUES (220, 413, N'Rau Rừng Luộc Chấm Kho Quẹt Tóp Mỡ', N'Đĩa rau dớn rừng Hòa Bắc luộc xanh mướt chấm kho quẹt tôm khô tóp mỡ đậm đà.', 55000, 1, 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=800&q=80', NULL);
GO
SET IDENTITY_INSERT [dbo].[menu_items] OFF;
GO

/****** Data for Table [dbo].[menu_item_tastes] (237 rows) ******/
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (18, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (18, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (19, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (19, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (20, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (20, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (21, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (21, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (22, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (22, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (23, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (23, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (27, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (27, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (28, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (28, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (59, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (59, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (59, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (60, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (60, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (61, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (61, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (62, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (62, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (63, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (63, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (63, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (64, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (64, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (65, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (65, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (66, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (66, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (66, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (67, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (67, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (68, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (68, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (69, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (69, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (70, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (70, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (70, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (71, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (71, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (72, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (72, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (72, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (73, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (73, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (73, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (74, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (74, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (75, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (75, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (154, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (154, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (155, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (155, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (155, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (156, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (156, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (157, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (157, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (157, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (158, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (158, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (159, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (159, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (159, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (160, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (160, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (160, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (161, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (161, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (161, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (162, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (162, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (162, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (163, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (163, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (163, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (164, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (164, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (164, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (165, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (165, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (166, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (166, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (167, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (167, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (167, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (168, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (168, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (168, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (169, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (169, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (169, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (170, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (170, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (170, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (171, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (171, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (171, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (172, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (172, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (172, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (173, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (173, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (173, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (174, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (174, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (174, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (175, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (175, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (176, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (176, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (176, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (177, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (177, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (177, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (178, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (178, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (178, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (179, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (179, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (179, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (180, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (180, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (181, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (181, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (181, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (182, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (182, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (182, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (183, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (183, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (183, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (184, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (184, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (185, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (186, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (186, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (186, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (187, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (187, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (187, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (188, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (188, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (189, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (189, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (190, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (190, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (190, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (191, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (191, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (191, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (192, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (192, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (193, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (193, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (193, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (194, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (194, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (195, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (195, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (195, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (196, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (196, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (196, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (197, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (197, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (198, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (198, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (199, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (199, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (199, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (200, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (200, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (200, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (201, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (201, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (201, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (202, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (202, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (202, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (203, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (203, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (203, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (204, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (204, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (205, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (205, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (205, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (206, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (206, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (206, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (207, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (207, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (207, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (208, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (208, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (208, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (209, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (209, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (209, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (210, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (210, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (211, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (211, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (211, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (212, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (212, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (212, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (213, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (213, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (213, 5);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (214, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (214, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (215, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (215, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (215, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (216, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (216, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (216, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (217, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (217, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (218, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (218, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (218, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (219, 2);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (219, 3);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (219, 6);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (220, 1);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (220, 4);
INSERT INTO [dbo].[menu_item_tastes] ([menu_item_id], [taste_id]) VALUES (220, 5);
GO

/****** Data for Table [dbo].[attractions] (14 rows) ******/
INSERT INTO [dbo].[attractions] ([place_id], [place_type], [category_id], [ticket_price], [visit_duration_minutes]) VALUES (97, 'ATTRACTION', 4, 900000, 360);
INSERT INTO [dbo].[attractions] ([place_id], [place_type], [category_id], [ticket_price], [visit_duration_minutes]) VALUES (98, 'ATTRACTION', 5, 0, 180);
INSERT INTO [dbo].[attractions] ([place_id], [place_type], [category_id], [ticket_price], [visit_duration_minutes]) VALUES (99, 'ATTRACTION', 3, 40000, 120);
INSERT INTO [dbo].[attractions] ([place_id], [place_type], [category_id], [ticket_price], [visit_duration_minutes]) VALUES (100, 'ATTRACTION', 3, 0, 60);
INSERT INTO [dbo].[attractions] ([place_id], [place_type], [category_id], [ticket_price], [visit_duration_minutes]) VALUES (101, 'ATTRACTION', 3, 60000, 90);
INSERT INTO [dbo].[attractions] ([place_id], [place_type], [category_id], [ticket_price], [visit_duration_minutes]) VALUES (102, 'ATTRACTION', 1, 0, 120);
INSERT INTO [dbo].[attractions] ([place_id], [place_type], [category_id], [ticket_price], [visit_duration_minutes]) VALUES (428, 'ATTRACTION', 2, 0, 120);
INSERT INTO [dbo].[attractions] ([place_id], [place_type], [category_id], [ticket_price], [visit_duration_minutes]) VALUES (429, 'ATTRACTION', 2, 0, 150);
INSERT INTO [dbo].[attractions] ([place_id], [place_type], [category_id], [ticket_price], [visit_duration_minutes]) VALUES (430, 'ATTRACTION', 2, 100000, 210);
INSERT INTO [dbo].[attractions] ([place_id], [place_type], [category_id], [ticket_price], [visit_duration_minutes]) VALUES (431, 'ATTRACTION', 4, 450000, 300);
INSERT INTO [dbo].[attractions] ([place_id], [place_type], [category_id], [ticket_price], [visit_duration_minutes]) VALUES (432, 'ATTRACTION', 4, 200000, 180);
INSERT INTO [dbo].[attractions] ([place_id], [place_type], [category_id], [ticket_price], [visit_duration_minutes]) VALUES (433, 'ATTRACTION', 1, 0, 120);
INSERT INTO [dbo].[attractions] ([place_id], [place_type], [category_id], [ticket_price], [visit_duration_minutes]) VALUES (434, 'ATTRACTION', 3, 0, 60);
INSERT INTO [dbo].[attractions] ([place_id], [place_type], [category_id], [ticket_price], [visit_duration_minutes]) VALUES (435, 'ATTRACTION', 5, 0, 60);
GO

/****** Data for Table [dbo].[place_images] (123 rows) ******/
SET IDENTITY_INSERT [dbo].[place_images] ON;
GO
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (125, 370, '/places/real-stays/furama-resort-danang.jpg', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (126, 373, '/places/real-stays/haian-beach-hotel-spa.webp', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (127, 374, '/places/real-stays/sala-danang-beach.jpg', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (128, 377, '/places/real-stays/furama-resort-danang.jpg', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (129, 378, '/places/real-stays/naman-retreat.jpg', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (130, 379, '/places/real-stays/tia-wellness-resort.webp', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (131, 380, '/places/real-stays/rom-casa-hostel.jpg', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (132, 381, '/places/real-stays/scala-hostel.jpg', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (133, 382, '/places/real-stays/backpacker-hostel-spa.jpg', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (134, 383, '/places/real-stays/moc-house-homestay.jpg', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (135, 384, '/places/real-stays/banana-flower-homestay.jpg', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (136, 385, '/places/real-stays/little-flower-homestay.jpg', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (137, 386, '/places/real-stays/dolphin-hotel-apartment.jpg', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (138, 387, '/places/real-stays/sanayen-villa-residences.png', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (139, 388, '/places/real-stays/lantana-house-boutique.jpg', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (140, 389, '/places/real-stays/sala-danang-beach.jpg', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (141, 390, '/places/real-stays/haian-beach-hotel-spa.webp', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (142, 391, '/places/real-stays/monarque-hotel-danang.webp', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (247, 1, 'https://images.unsplash.com/photo-1559847844-5315695dadae?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (248, 1, 'https://images.unsplash.com/photo-1544025162-d76694265947?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (249, 1, 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (250, 1, 'https://images.unsplash.com/photo-1579631542720-3a87824fff86?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (251, 2, 'https://images.unsplash.com/photo-1565299585323-38d6b0865b47?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (252, 2, 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (253, 2, 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (254, 3, 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (255, 3, 'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (256, 4, 'https://images.unsplash.com/photo-1555126634-323283e090fa?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (257, 4, 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (258, 7, 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (259, 7, 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (260, 92, 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (261, 92, 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (262, 92, 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (263, 93, 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (264, 93, 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (265, 94, 'https://images.unsplash.com/photo-1543353071-873f17a7a088?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (266, 94, 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (267, 95, 'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (268, 95, 'https://images.unsplash.com/photo-1612927601601-6638404737ce?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (269, 96, 'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (270, 96, 'https://images.unsplash.com/photo-1559847844-5315695dadae?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (271, 403, 'https://images.unsplash.com/photo-1547592166-23ac45744acd?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (272, 403, 'https://images.unsplash.com/photo-1559847844-5315695dadae?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (273, 404, 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (274, 404, 'https://images.unsplash.com/photo-1547592166-23ac45744acd?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (275, 405, 'https://images.unsplash.com/photo-1555126634-323283e090fa?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (276, 405, 'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (277, 406, 'https://images.unsplash.com/photo-1612927601601-6638404737ce?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (278, 406, 'https://images.unsplash.com/photo-1555126634-323283e090fa?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (279, 407, 'https://images.unsplash.com/photo-1488477181946-6428a0291777?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (280, 407, 'https://images.unsplash.com/photo-1551024709-8f23befc6f87?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (281, 408, 'https://images.unsplash.com/photo-1565299507177-b0ac66763828?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (282, 408, 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (283, 409, 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (284, 409, 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (285, 409, 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (286, 410, 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (287, 410, 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (288, 411, 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (289, 411, 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (290, 412, 'https://images.unsplash.com/photo-1544025162-d76694265947?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (291, 412, 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (292, 413, 'https://images.unsplash.com/photo-1598515214211-89d3c73ae83b?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (293, 413, 'https://images.unsplash.com/photo-1544025162-d76694265947?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (294, 414, 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (295, 414, 'https://images.unsplash.com/photo-1564013799919-ab600027ffc6?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (296, 414, 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (297, 415, 'https://images.unsplash.com/photo-1564013799919-ab600027ffc6?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (298, 415, 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (299, 415, 'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (300, 416, 'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (301, 416, 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (302, 417, 'https://images.unsplash.com/photo-1587061949409-02df41d5e562?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (303, 417, 'https://images.unsplash.com/photo-1478131143081-80f7f84ca84d?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (304, 418, 'https://images.unsplash.com/photo-1580587771525-78b9dba3b914?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (305, 418, 'https://images.unsplash.com/photo-1564013799919-ab600027ffc6?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (306, 419, 'https://images.unsplash.com/photo-1499793983690-e29da59ef1c2?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (307, 419, 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (308, 420, 'https://images.unsplash.com/photo-1518780664697-55e3ad937233?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (309, 420, 'https://images.unsplash.com/photo-1564013799919-ab600027ffc6?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (310, 421, 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (311, 421, 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (312, 422, 'https://images.unsplash.com/photo-1540518614846-7ede433c4ef1?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (313, 422, 'https://images.unsplash.com/photo-1564013799919-ab600027ffc6?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (314, 423, 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (315, 423, 'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (316, 424, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (317, 424, 'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (318, 425, 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (319, 425, 'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (320, 426, 'https://images.unsplash.com/photo-1555854877-bab0e564b8d5?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (321, 426, 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (322, 427, 'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (323, 427, 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (324, 97, 'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (325, 97, 'https://images.unsplash.com/photo-1528127269322-539801943592?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (326, 98, 'https://images.unsplash.com/photo-1546587348-d12660c30c50?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (327, 98, 'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (328, 99, 'https://images.unsplash.com/photo-1528127269322-539801943592?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (329, 99, 'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (330, 100, 'https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (331, 100, 'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (332, 101, 'https://images.unsplash.com/photo-1544644181-1484b3fdfc62?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (333, 101, 'https://images.unsplash.com/photo-1528127269322-539801943592?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (334, 102, 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (335, 102, 'https://images.unsplash.com/photo-1544025162-d76694265947?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (336, 428, 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (337, 428, 'https://images.unsplash.com/photo-1546587348-d12660c30c50?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (338, 429, 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (339, 429, 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (340, 430, 'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (341, 430, 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (342, 431, 'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (343, 431, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (344, 432, 'https://images.unsplash.com/photo-1513883049090-d0b7439799bf?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (345, 432, 'https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (346, 433, 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (347, 433, 'https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (348, 434, 'https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (349, 434, 'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=1200&q=80', 0);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (350, 435, 'https://images.unsplash.com/photo-1546587348-d12660c30c50?w=1200&q=80', 1);
INSERT INTO [dbo].[place_images] ([image_id], [place_id], [image_url], [is_cover]) VALUES (351, 435, 'https://images.unsplash.com/photo-1528127269322-539801943592?w=1200&q=80', 0);
GO
SET IDENTITY_INSERT [dbo].[place_images] OFF;
GO

/****** Data for Table [dbo].[opening_hours] (483 rows) ******/
SET IDENTITY_INSERT [dbo].[opening_hours] ON;
GO
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (498, 1, 1, '09:00:00', '23:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (499, 1, 2, '09:00:00', '23:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (500, 1, 3, '09:00:00', '23:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (501, 1, 4, '09:00:00', '23:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (502, 1, 5, '09:00:00', '23:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (503, 1, 6, '09:00:00', '23:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (504, 1, 7, '09:00:00', '23:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (505, 2, 1, '10:00:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (506, 2, 2, '10:00:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (507, 2, 3, '10:00:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (508, 2, 4, '10:00:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (509, 2, 5, '10:00:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (510, 2, 6, '10:00:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (511, 2, 7, '10:00:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (512, 3, 1, '06:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (513, 3, 2, '06:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (514, 3, 3, '06:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (515, 3, 4, '06:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (516, 3, 5, '06:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (517, 3, 6, '06:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (518, 3, 7, '06:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (519, 4, 1, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (520, 4, 2, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (521, 4, 3, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (522, 4, 4, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (523, 4, 5, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (524, 4, 6, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (525, 4, 7, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (526, 7, 1, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (527, 7, 2, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (528, 7, 3, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (529, 7, 4, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (530, 7, 5, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (531, 7, 6, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (532, 7, 7, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (533, 92, 1, '09:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (534, 92, 2, '09:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (535, 92, 3, '09:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (536, 92, 4, '09:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (537, 92, 5, '09:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (538, 92, 6, '09:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (539, 92, 7, '09:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (540, 93, 1, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (541, 93, 2, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (542, 93, 3, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (543, 93, 4, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (544, 93, 5, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (545, 93, 6, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (546, 93, 7, '06:00:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (547, 94, 1, '10:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (548, 94, 2, '10:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (549, 94, 3, '10:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (550, 94, 4, '10:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (551, 94, 5, '10:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (552, 94, 6, '10:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (553, 94, 7, '10:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (554, 95, 1, '06:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (555, 95, 2, '06:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (556, 95, 3, '06:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (557, 95, 4, '06:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (558, 95, 5, '06:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (559, 95, 6, '06:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (560, 95, 7, '06:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (561, 96, 1, '09:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (562, 96, 2, '09:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (563, 96, 3, '09:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (564, 96, 4, '09:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (565, 96, 5, '09:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (566, 96, 6, '09:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (567, 96, 7, '09:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (568, 403, 1, '10:30:00', '23:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (569, 403, 2, '10:30:00', '23:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (570, 403, 3, '10:30:00', '23:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (571, 403, 4, '10:30:00', '23:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (572, 403, 5, '10:30:00', '23:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (573, 403, 6, '10:30:00', '23:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (574, 403, 7, '10:30:00', '23:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (575, 404, 1, '10:00:00', '22:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (576, 404, 2, '10:00:00', '22:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (577, 404, 3, '10:00:00', '22:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (578, 404, 4, '10:00:00', '22:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (579, 404, 5, '10:00:00', '22:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (580, 404, 6, '10:00:00', '22:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (581, 404, 7, '10:00:00', '22:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (582, 405, 1, '14:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (583, 405, 2, '14:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (584, 405, 3, '14:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (585, 405, 4, '14:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (586, 405, 5, '14:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (587, 405, 6, '14:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (588, 405, 7, '14:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (589, 406, 1, '06:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (590, 406, 2, '06:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (591, 406, 3, '06:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (592, 406, 4, '06:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (593, 406, 5, '06:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (594, 406, 6, '06:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (595, 406, 7, '06:30:00', '21:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (596, 407, 1, '08:00:00', '22:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (597, 407, 2, '08:00:00', '22:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (598, 407, 3, '08:00:00', '22:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (599, 407, 4, '08:00:00', '22:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (600, 407, 5, '08:00:00', '22:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (601, 407, 6, '08:00:00', '22:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (602, 407, 7, '08:00:00', '22:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (603, 408, 1, '14:30:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (604, 408, 2, '14:30:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (605, 408, 3, '14:30:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (606, 408, 4, '14:30:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (607, 408, 5, '14:30:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (608, 408, 6, '14:30:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (609, 408, 7, '14:30:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (610, 409, 1, '06:30:00', '23:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (611, 409, 2, '06:30:00', '23:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (612, 409, 3, '06:30:00', '23:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (613, 409, 4, '06:30:00', '23:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (614, 409, 5, '06:30:00', '23:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (615, 409, 6, '06:30:00', '23:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (616, 409, 7, '06:30:00', '23:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (617, 410, 1, '07:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (618, 410, 2, '07:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (619, 410, 3, '07:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (620, 410, 4, '07:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (621, 410, 5, '07:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (622, 410, 6, '07:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (623, 410, 7, '07:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (624, 411, 1, '09:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (625, 411, 2, '09:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (626, 411, 3, '09:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (627, 411, 4, '09:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (628, 411, 5, '09:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (629, 411, 6, '09:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (630, 411, 7, '09:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (631, 412, 1, '09:30:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (632, 412, 2, '09:30:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (633, 412, 3, '09:30:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (634, 412, 4, '09:30:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (635, 412, 5, '09:30:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (636, 412, 6, '09:30:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (637, 412, 7, '09:30:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (638, 413, 1, '09:00:00', '20:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (639, 413, 2, '09:00:00', '20:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (640, 413, 3, '09:00:00', '20:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (641, 413, 4, '09:00:00', '20:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (642, 413, 5, '09:00:00', '20:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (643, 413, 6, '09:00:00', '20:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (644, 413, 7, '09:00:00', '20:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (645, 414, 1, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (646, 414, 2, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (647, 414, 3, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (648, 414, 4, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (649, 414, 5, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (650, 414, 6, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (651, 414, 7, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (652, 415, 1, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (653, 415, 2, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (654, 415, 3, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (655, 415, 4, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (656, 415, 5, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (657, 415, 6, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (658, 415, 7, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (659, 416, 1, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (660, 416, 2, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (661, 416, 3, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (662, 416, 4, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (663, 416, 5, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (664, 416, 6, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (665, 416, 7, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (666, 417, 1, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (667, 417, 2, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (668, 417, 3, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (669, 417, 4, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (670, 417, 5, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (671, 417, 6, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (672, 417, 7, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (673, 418, 1, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (674, 418, 2, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (675, 418, 3, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (676, 418, 4, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (677, 418, 5, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (678, 418, 6, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (679, 418, 7, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (680, 419, 1, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (681, 419, 2, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (682, 419, 3, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (683, 419, 4, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (684, 419, 5, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (685, 419, 6, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (686, 419, 7, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (687, 420, 1, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (688, 420, 2, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (689, 420, 3, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (690, 420, 4, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (691, 420, 5, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (692, 420, 6, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (693, 420, 7, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (694, 421, 1, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (695, 421, 2, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (696, 421, 3, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (697, 421, 4, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (698, 421, 5, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (699, 421, 6, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (700, 421, 7, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (701, 422, 1, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (702, 422, 2, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (703, 422, 3, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (704, 422, 4, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (705, 422, 5, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (706, 422, 6, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (707, 422, 7, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (708, 423, 1, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (709, 423, 2, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (710, 423, 3, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (711, 423, 4, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (712, 423, 5, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (713, 423, 6, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (714, 423, 7, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (715, 424, 1, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (716, 424, 2, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (717, 424, 3, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (718, 424, 4, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (719, 424, 5, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (720, 424, 6, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (721, 424, 7, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (722, 425, 1, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (723, 425, 2, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (724, 425, 3, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (725, 425, 4, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (726, 425, 5, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (727, 425, 6, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (728, 425, 7, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (729, 426, 1, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (730, 426, 2, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (731, 426, 3, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (732, 426, 4, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (733, 426, 5, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (734, 426, 6, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (735, 426, 7, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (736, 427, 1, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (737, 427, 2, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (738, 427, 3, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (739, 427, 4, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (740, 427, 5, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (741, 427, 6, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (742, 427, 7, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (743, 97, 1, '07:30:00', '19:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (744, 97, 2, '07:30:00', '19:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (745, 97, 3, '07:30:00', '19:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (746, 97, 4, '07:30:00', '19:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (747, 97, 5, '07:30:00', '19:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (748, 97, 6, '07:30:00', '19:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (749, 97, 7, '07:30:00', '19:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (750, 98, 1, '06:00:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (751, 98, 2, '06:00:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (752, 98, 3, '06:00:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (753, 98, 4, '06:00:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (754, 98, 5, '06:00:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (755, 98, 6, '06:00:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (756, 98, 7, '06:00:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (757, 99, 1, '07:00:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (758, 99, 2, '07:00:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (759, 99, 3, '07:00:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (760, 99, 4, '07:00:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (761, 99, 5, '07:00:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (762, 99, 6, '07:00:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (763, 99, 7, '07:00:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (764, 100, 1, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (765, 100, 2, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (766, 100, 3, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (767, 100, 4, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (768, 100, 5, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (769, 100, 6, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (770, 100, 7, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (771, 101, 1, '07:30:00', '17:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (772, 101, 2, '07:30:00', '17:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (773, 101, 3, '07:30:00', '17:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (774, 101, 4, '07:30:00', '17:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (775, 101, 5, '07:30:00', '17:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (776, 101, 6, '07:30:00', '17:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (777, 101, 7, '07:30:00', '17:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (778, 102, 1, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (779, 102, 2, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (780, 102, 3, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (781, 102, 4, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (782, 102, 5, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (783, 102, 6, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (784, 102, 7, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (785, 428, 1, '06:00:00', '18:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (786, 428, 2, '06:00:00', '18:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (787, 428, 3, '06:00:00', '18:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (788, 428, 4, '06:00:00', '18:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (789, 428, 5, '06:00:00', '18:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (790, 428, 6, '06:00:00', '18:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (791, 428, 7, '06:00:00', '18:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (792, 429, 1, '05:30:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (793, 429, 2, '05:30:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (794, 429, 3, '05:30:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (795, 429, 4, '05:30:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (796, 429, 5, '05:30:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (797, 429, 6, '05:30:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (798, 429, 7, '05:30:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (799, 430, 1, '07:30:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (800, 430, 2, '07:30:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (801, 430, 3, '07:30:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (802, 430, 4, '07:30:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (803, 430, 5, '07:30:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (804, 430, 6, '07:30:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (805, 430, 7, '07:30:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (806, 431, 1, '08:00:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (807, 431, 2, '08:00:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (808, 431, 3, '08:00:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (809, 431, 4, '08:00:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (810, 431, 5, '08:00:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (811, 431, 6, '08:00:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (812, 431, 7, '08:00:00', '17:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (813, 432, 1, '15:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (814, 432, 2, '15:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (815, 432, 3, '15:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (816, 432, 4, '15:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (817, 432, 5, '15:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (818, 432, 6, '15:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (819, 432, 7, '15:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (820, 433, 1, '05:00:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (821, 433, 2, '05:00:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (822, 433, 3, '05:00:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (823, 433, 4, '05:00:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (824, 433, 5, '05:00:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (825, 433, 6, '05:00:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (826, 433, 7, '05:00:00', '18:30:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (827, 434, 1, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (828, 434, 2, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (829, 434, 3, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (830, 434, 4, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (831, 434, 5, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (832, 434, 6, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (833, 434, 7, '00:00:00', '23:59:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (834, 435, 1, '05:30:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (835, 435, 2, '05:30:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (836, 435, 3, '05:30:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (837, 435, 4, '05:30:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (838, 435, 5, '05:30:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (839, 435, 6, '05:30:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (840, 435, 7, '05:30:00', '21:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (841, 377, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (842, 377, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (843, 377, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (844, 377, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (845, 377, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (846, 377, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (847, 377, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (848, 378, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (849, 378, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (850, 378, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (851, 378, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (852, 378, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (853, 378, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (854, 378, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (855, 379, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (856, 379, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (857, 379, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (858, 379, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (859, 379, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (860, 379, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (861, 379, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (862, 380, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (863, 380, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (864, 380, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (865, 380, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (866, 380, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (867, 380, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (868, 380, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (869, 381, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (870, 381, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (871, 381, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (872, 381, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (873, 381, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (874, 381, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (875, 381, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (876, 382, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (877, 382, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (878, 382, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (879, 382, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (880, 382, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (881, 382, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (882, 382, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (883, 383, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (884, 383, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (885, 383, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (886, 383, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (887, 383, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (888, 383, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (889, 383, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (890, 384, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (891, 384, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (892, 384, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (893, 384, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (894, 384, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (895, 384, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (896, 384, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (897, 385, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (898, 385, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (899, 385, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (900, 385, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (901, 385, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (902, 385, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (903, 385, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (904, 386, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (905, 386, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (906, 386, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (907, 386, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (908, 386, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (909, 386, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (910, 386, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (911, 387, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (912, 387, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (913, 387, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (914, 387, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (915, 387, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (916, 387, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (917, 387, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (918, 388, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (919, 388, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (920, 388, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (921, 388, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (922, 388, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (923, 388, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (924, 388, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (925, 389, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (926, 389, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (927, 389, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (928, 389, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (929, 389, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (930, 389, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (931, 389, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (932, 390, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (933, 390, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (934, 390, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (935, 390, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (936, 390, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (937, 390, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (938, 390, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (939, 391, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (940, 391, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (941, 391, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (942, 391, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (943, 391, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (944, 391, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (945, 391, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (946, 370, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (947, 370, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (948, 370, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (949, 370, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (950, 370, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (951, 370, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (952, 370, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (953, 371, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (954, 371, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (955, 371, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (956, 371, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (957, 371, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (958, 371, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (959, 371, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (960, 372, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (961, 372, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (962, 372, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (963, 372, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (964, 372, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (965, 372, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (966, 372, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (967, 373, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (968, 373, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (969, 373, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (970, 373, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (971, 373, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (972, 373, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (973, 373, 7, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (974, 374, 1, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (975, 374, 2, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (976, 374, 3, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (977, 374, 4, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (978, 374, 5, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (979, 374, 6, '08:00:00', '22:00:00');
INSERT INTO [dbo].[opening_hours] ([opening_id], [place_id], [day_of_week], [open_time], [close_time]) VALUES (980, 374, 7, '08:00:00', '22:00:00');
GO
SET IDENTITY_INSERT [dbo].[opening_hours] OFF;
GO

/****** Data for Table [dbo].[reviews] (82 rows) ******/
SET IDENTITY_INSERT [dbo].[reviews] ON;
GO
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (13, 341, 377, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 1.', 'APPROVED', 1, '2026-11-13 00:54:46.268', '2026-11-13 00:54:46.268', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (14, 342, 377, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 2.', 'APPROVED', 1, '2026-11-13 00:54:46.273', '2026-11-13 00:54:46.273', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (15, 343, 377, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 3.', 'APPROVED', 1, '2026-11-13 00:54:46.273', '2026-11-13 00:54:46.273', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (16, 344, 377, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 4.', 'APPROVED', 1, '2026-11-13 00:54:46.273', '2026-11-13 00:54:46.273', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (17, 345, 377, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 5.', 'APPROVED', 1, '2026-11-13 00:54:46.273', '2026-11-13 00:54:46.273', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (18, 346, 377, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 6.', 'APPROVED', 1, '2026-11-13 00:54:46.273', '2026-11-13 00:54:46.273', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (19, 347, 377, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 7.', 'APPROVED', 1, '2026-11-13 00:54:46.273', '2026-11-13 00:54:46.273', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (20, 348, 377, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 8.', 'APPROVED', 1, '2026-11-13 00:54:46.273', '2026-11-13 00:54:46.273', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (21, 341, 378, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 1.', 'APPROVED', 1, '2026-11-13 00:54:46.298', '2026-11-13 00:54:46.298', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (22, 342, 378, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 2.', 'APPROVED', 1, '2026-11-13 00:54:46.298', '2026-11-13 00:54:46.298', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (23, 343, 378, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 3.', 'APPROVED', 1, '2026-11-13 00:54:46.298', '2026-11-13 00:54:46.298', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (24, 341, 379, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 1.', 'APPROVED', 1, '2026-11-13 00:54:46.303', '2026-11-13 00:54:46.303', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (25, 342, 379, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 2.', 'APPROVED', 1, '2026-11-13 00:54:46.303', '2026-11-13 00:54:46.303', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (26, 343, 379, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 3.', 'APPROVED', 1, '2026-11-13 00:54:46.303', '2026-11-13 00:54:46.303', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (27, 344, 379, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 4.', 'APPROVED', 1, '2026-11-13 00:54:46.308', '2026-11-13 00:54:46.308', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (28, 345, 379, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 5.', 'APPROVED', 1, '2026-11-13 00:54:46.308', '2026-11-13 00:54:46.308', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (29, 346, 379, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 6.', 'APPROVED', 1, '2026-11-13 00:54:46.308', '2026-11-13 00:54:46.308', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (30, 347, 379, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 7.', 'APPROVED', 1, '2026-11-13 00:54:46.308', '2026-11-13 00:54:46.308', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (31, 348, 379, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 8.', 'APPROVED', 1, '2026-11-13 00:54:46.308', '2026-11-13 00:54:46.308', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (32, 349, 379, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 9.', 'APPROVED', 1, '2026-11-13 00:54:46.308', '2026-11-13 00:54:46.308', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (33, 350, 379, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 10.', 'APPROVED', 1, '2026-11-13 00:54:46.308', '2026-11-13 00:54:46.308', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (34, 341, 380, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 1.', 'APPROVED', 1, '2026-11-13 00:54:46.313', '2026-11-13 00:54:46.313', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (35, 342, 380, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 2.', 'APPROVED', 1, '2026-11-13 00:54:46.313', '2026-11-13 00:54:46.313', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (36, 343, 380, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 3.', 'APPROVED', 1, '2026-11-13 00:54:46.313', '2026-11-13 00:54:46.313', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (37, 344, 380, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 4.', 'APPROVED', 1, '2026-11-13 00:54:46.313', '2026-11-13 00:54:46.313', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (38, 345, 380, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 5.', 'APPROVED', 1, '2026-11-13 00:54:46.313', '2026-11-13 00:54:46.313', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (39, 341, 381, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 1.', 'APPROVED', 1, '2026-11-13 00:54:46.318', '2026-11-13 00:54:46.318', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (40, 342, 381, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 2.', 'APPROVED', 1, '2026-11-13 00:54:46.318', '2026-11-13 00:54:46.318', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (41, 343, 381, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 3.', 'APPROVED', 1, '2026-11-13 00:54:46.323', '2026-11-13 00:54:46.323', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (42, 344, 381, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 4.', 'APPROVED', 1, '2026-11-13 00:54:46.323', '2026-11-13 00:54:46.323', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (43, 345, 381, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 5.', 'APPROVED', 1, '2026-11-13 00:54:46.328', '2026-11-13 00:54:46.328', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (44, 346, 381, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 6.', 'APPROVED', 1, '2026-11-13 00:54:46.328', '2026-11-13 00:54:46.328', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (45, 341, 382, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 1.', 'APPROVED', 1, '2026-11-13 00:54:46.338', '2026-11-13 00:54:46.338', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (46, 342, 382, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 2.', 'APPROVED', 1, '2026-11-13 00:54:46.338', '2026-11-13 00:54:46.338', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (47, 343, 382, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 3.', 'APPROVED', 1, '2026-11-13 00:54:46.338', '2026-11-13 00:54:46.338', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (48, 341, 383, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 1.', 'APPROVED', 1, '2026-11-13 00:54:46.338', '2026-11-13 00:54:46.338', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (49, 342, 383, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 2.', 'APPROVED', 1, '2026-11-13 00:54:46.338', '2026-11-13 00:54:46.338', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (50, 343, 383, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 3.', 'APPROVED', 1, '2026-11-13 00:54:46.338', '2026-11-13 00:54:46.338', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (51, 344, 383, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 4.', 'APPROVED', 1, '2026-11-13 00:54:46.344', '2026-11-13 00:54:46.344', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (52, 345, 383, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 5.', 'APPROVED', 1, '2026-11-13 00:54:46.344', '2026-11-13 00:54:46.344', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (53, 346, 383, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 6.', 'APPROVED', 1, '2026-11-13 00:54:46.344', '2026-11-13 00:54:46.344', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (54, 347, 383, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 7.', 'APPROVED', 1, '2026-11-13 00:54:46.344', '2026-11-13 00:54:46.344', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (55, 348, 383, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 8.', 'APPROVED', 1, '2026-11-13 00:54:46.344', '2026-11-13 00:54:46.344', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (56, 341, 384, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 1.', 'APPROVED', 1, '2026-11-13 00:54:46.348', '2026-11-13 00:54:46.348', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (57, 342, 384, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 2.', 'APPROVED', 1, '2026-11-13 00:54:46.348', '2026-11-13 00:54:46.348', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (58, 343, 384, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 3.', 'APPROVED', 1, '2026-11-13 00:54:46.348', '2026-11-13 00:54:46.348', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (59, 344, 384, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 4.', 'APPROVED', 1, '2026-11-13 00:54:46.348', '2026-11-13 00:54:46.348', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (60, 341, 385, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 1.', 'APPROVED', 1, '2026-11-13 00:54:46.353', '2026-11-13 00:54:46.353', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (61, 342, 385, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 2.', 'APPROVED', 1, '2026-11-13 00:54:46.353', '2026-11-13 00:54:46.353', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (62, 343, 385, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 3.', 'APPROVED', 1, '2026-11-13 00:54:46.353', '2026-11-13 00:54:46.353', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (63, 344, 385, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 4.', 'APPROVED', 1, '2026-11-13 00:54:46.353', '2026-11-13 00:54:46.353', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (64, 345, 385, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 5.', 'APPROVED', 1, '2026-11-13 00:54:46.353', '2026-11-13 00:54:46.353', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (65, 341, 386, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 1.', 'APPROVED', 1, '2026-11-13 00:54:46.359', '2026-11-13 00:54:46.359', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (66, 342, 386, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 2.', 'APPROVED', 1, '2026-11-13 00:54:46.359', '2026-11-13 00:54:46.359', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (67, 343, 386, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 3.', 'APPROVED', 1, '2026-11-13 00:54:46.359', '2026-11-13 00:54:46.359', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (68, 344, 386, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 4.', 'APPROVED', 1, '2026-11-13 00:54:46.359', '2026-11-13 00:54:46.359', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (69, 345, 386, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 5.', 'APPROVED', 1, '2026-11-13 00:54:46.359', '2026-11-13 00:54:46.359', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (70, 346, 386, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 6.', 'APPROVED', 1, '2026-11-13 00:54:46.359', '2026-11-13 00:54:46.359', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (71, 341, 387, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 1.', 'APPROVED', 1, '2026-11-13 00:54:46.363', '2026-11-13 00:54:46.363', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (72, 342, 387, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 2.', 'APPROVED', 1, '2026-11-13 00:54:46.363', '2026-11-13 00:54:46.363', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (73, 343, 387, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 3.', 'APPROVED', 1, '2026-11-13 00:54:46.363', '2026-11-13 00:54:46.363', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (74, 341, 388, 5, N'[Mẫu Ranking] Trải nghiệm lưu trú 5/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 1.', 'APPROVED', 1, '2026-11-13 00:54:46.368', '2026-11-13 00:54:46.368', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (75, 342, 388, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 2.', 'APPROVED', 1, '2026-11-13 00:54:46.368', '2026-11-13 00:54:46.368', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (76, 343, 388, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 3.', 'APPROVED', 1, '2026-11-13 00:54:46.368', '2026-11-13 00:54:46.368', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (77, 344, 388, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 4.', 'APPROVED', 1, '2026-11-13 00:54:46.368', '2026-11-13 00:54:46.368', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (78, 345, 388, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 5.', 'APPROVED', 1, '2026-11-13 00:54:46.368', '2026-11-13 00:54:46.368', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (79, 341, 389, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 1.', 'APPROVED', 1, '2026-11-13 00:54:46.373', '2026-11-13 00:54:46.373', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (80, 342, 389, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 2.', 'APPROVED', 1, '2026-11-13 00:54:46.373', '2026-11-13 00:54:46.373', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (81, 343, 389, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 3.', 'APPROVED', 1, '2026-11-13 00:54:46.373', '2026-11-13 00:54:46.373', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (82, 344, 389, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 4.', 'APPROVED', 1, '2026-11-13 00:54:46.373', '2026-11-13 00:54:46.373', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (83, 345, 389, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 5.', 'APPROVED', 1, '2026-11-13 00:54:46.373', '2026-11-13 00:54:46.373', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (84, 346, 389, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 6.', 'APPROVED', 1, '2026-11-13 00:54:46.378', '2026-11-13 00:54:46.378', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (85, 347, 389, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 7.', 'APPROVED', 1, '2026-11-13 00:54:46.378', '2026-11-13 00:54:46.378', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (86, 341, 390, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 1.', 'APPROVED', 1, '2026-11-13 00:54:46.383', '2026-11-13 00:54:46.383', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (87, 342, 390, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 2.', 'APPROVED', 1, '2026-11-13 00:54:46.383', '2026-11-13 00:54:46.383', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (88, 343, 390, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 3.', 'APPROVED', 1, '2026-11-13 00:54:46.383', '2026-11-13 00:54:46.383', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (89, 341, 391, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 1.', 'APPROVED', 1, '2026-11-13 00:54:46.388', '2026-11-13 00:54:46.388', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (90, 342, 391, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 2.', 'APPROVED', 1, '2026-11-13 00:54:46.388', '2026-11-13 00:54:46.388', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (91, 343, 391, 4, N'[Mẫu Ranking] Trải nghiệm lưu trú 4/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 3.', 'APPROVED', 1, '2026-11-13 00:54:46.388', '2026-11-13 00:54:46.388', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (92, 344, 391, 3, N'[Mẫu Ranking] Trải nghiệm lưu trú 3/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 4.', 'APPROVED', 1, '2026-11-13 00:54:46.388', '2026-11-13 00:54:46.388', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (93, 345, 391, 3, N'[Mẫu Ranking] Trải nghiệm lưu trú 3/5. Phòng sạch, nhân viên thân thiện. Đánh giá giả lập số 5.', 'APPROVED', 1, '2026-11-13 00:54:46.388', '2026-11-13 00:54:46.388', NULL);
INSERT INTO [dbo].[reviews] ([review_id], [user_id], [place_id], [rating], [comment], [status], [moderated_by], [moderated_at], [created_at], [updated_at]) VALUES (94, 299, 433, 5, N'hay đẹp', 'APPROVED', NULL, NULL, '2026-12-01 12:39:39.301', NULL);
GO
SET IDENTITY_INSERT [dbo].[reviews] OFF;
GO

/****** Data for Table [dbo].[review_cooldowns] (82 rows) ******/
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (299, 433, '2026-12-01 12:39:39.301');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (341, 377, '2026-11-13 00:54:46.268');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (341, 378, '2026-11-13 00:54:46.298');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (341, 379, '2026-11-13 00:54:46.303');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (341, 380, '2026-11-13 00:54:46.313');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (341, 381, '2026-11-13 00:54:46.318');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (341, 382, '2026-11-13 00:54:46.338');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (341, 383, '2026-11-13 00:54:46.338');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (341, 384, '2026-11-13 00:54:46.348');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (341, 385, '2026-11-13 00:54:46.353');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (341, 386, '2026-11-13 00:54:46.359');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (341, 387, '2026-11-13 00:54:46.363');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (341, 388, '2026-11-13 00:54:46.368');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (341, 389, '2026-11-13 00:54:46.373');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (341, 390, '2026-11-13 00:54:46.383');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (341, 391, '2026-11-13 00:54:46.388');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (342, 377, '2026-11-13 00:54:46.273');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (342, 378, '2026-11-13 00:54:46.298');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (342, 379, '2026-11-13 00:54:46.303');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (342, 380, '2026-11-13 00:54:46.313');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (342, 381, '2026-11-13 00:54:46.318');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (342, 382, '2026-11-13 00:54:46.338');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (342, 383, '2026-11-13 00:54:46.338');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (342, 384, '2026-11-13 00:54:46.348');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (342, 385, '2026-11-13 00:54:46.353');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (342, 386, '2026-11-13 00:54:46.359');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (342, 387, '2026-11-13 00:54:46.363');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (342, 388, '2026-11-13 00:54:46.368');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (342, 389, '2026-11-13 00:54:46.373');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (342, 390, '2026-11-13 00:54:46.383');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (342, 391, '2026-11-13 00:54:46.388');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (343, 377, '2026-11-13 00:54:46.273');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (343, 378, '2026-11-13 00:54:46.298');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (343, 379, '2026-11-13 00:54:46.303');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (343, 380, '2026-11-13 00:54:46.313');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (343, 381, '2026-11-13 00:54:46.323');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (343, 382, '2026-11-13 00:54:46.338');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (343, 383, '2026-11-13 00:54:46.338');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (343, 384, '2026-11-13 00:54:46.348');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (343, 385, '2026-11-13 00:54:46.353');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (343, 386, '2026-11-13 00:54:46.359');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (343, 387, '2026-11-13 00:54:46.363');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (343, 388, '2026-11-13 00:54:46.368');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (343, 389, '2026-11-13 00:54:46.373');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (343, 390, '2026-11-13 00:54:46.383');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (343, 391, '2026-11-13 00:54:46.388');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (344, 377, '2026-11-13 00:54:46.273');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (344, 379, '2026-11-13 00:54:46.308');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (344, 380, '2026-11-13 00:54:46.313');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (344, 381, '2026-11-13 00:54:46.323');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (344, 383, '2026-11-13 00:54:46.344');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (344, 384, '2026-11-13 00:54:46.348');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (344, 385, '2026-11-13 00:54:46.353');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (344, 386, '2026-11-13 00:54:46.359');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (344, 388, '2026-11-13 00:54:46.368');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (344, 389, '2026-11-13 00:54:46.373');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (344, 391, '2026-11-13 00:54:46.388');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (345, 377, '2026-11-13 00:54:46.273');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (345, 379, '2026-11-13 00:54:46.308');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (345, 380, '2026-11-13 00:54:46.313');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (345, 381, '2026-11-13 00:54:46.328');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (345, 383, '2026-11-13 00:54:46.344');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (345, 385, '2026-11-13 00:54:46.353');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (345, 386, '2026-11-13 00:54:46.359');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (345, 388, '2026-11-13 00:54:46.368');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (345, 389, '2026-11-13 00:54:46.373');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (345, 391, '2026-11-13 00:54:46.388');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (346, 377, '2026-11-13 00:54:46.273');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (346, 379, '2026-11-13 00:54:46.308');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (346, 381, '2026-11-13 00:54:46.328');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (346, 383, '2026-11-13 00:54:46.344');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (346, 386, '2026-11-13 00:54:46.359');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (346, 389, '2026-11-13 00:54:46.378');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (347, 377, '2026-11-13 00:54:46.273');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (347, 379, '2026-11-13 00:54:46.308');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (347, 383, '2026-11-13 00:54:46.344');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (347, 389, '2026-11-13 00:54:46.378');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (348, 377, '2026-11-13 00:54:46.273');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (348, 379, '2026-11-13 00:54:46.308');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (348, 383, '2026-11-13 00:54:46.344');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (349, 379, '2026-11-13 00:54:46.308');
INSERT INTO [dbo].[review_cooldowns] ([user_id], [place_id], [last_reviewed_at]) VALUES (350, 379, '2026-11-13 00:54:46.308');
GO

/****** Data for Table [dbo].[itinerary_catalog_places] (45 rows) ******/
SET IDENTITY_INSERT [dbo].[itinerary_catalog_places] ON;
GO
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (1, N'homestay-nam-o-3', N'STAY', N'Nam Ô Coastal Village Homestay', N'Homestay ven vịnh Nguyễn Tất Thành gần rạn Nam Ô, giá tiết kiệm cho du khách tự túc.', N'Liên Chiểu, Đà Nẵng', 200000, N'Homestay', 3, NULL, N'https://images.unsplash.com/photo-1499793983690-e29da59ef1c2?w=600&q=80', 1, '2026-11-27 15:38:56.060', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (2, N'homestay-han-market-3', N'STAY', N'Han Market Homestay', N'Homestay gần chợ Hàn trung tâm thành phố; thuận tiện khám phá ẩm thực.', N'Hải Châu, Đà Nẵng', 250000, N'Homestay', 3, NULL, N'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=600&q=80', 1, '2026-11-27 15:38:56.070', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (3, N'homestay-old-town-3', N'STAY', N'Old Town & Cẩm Lệ Garden Homestay', N'Homestay nhà vườn yên tĩnh phong cách cổ điển bên bờ sông.', N'Cẩm Lệ, Đà Nẵng', 260000, N'Homestay', 3, NULL, N'https://images.unsplash.com/photo-1518780664697-55e3ad937233?w=600&q=80', 1, '2026-11-27 15:38:56.075', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (4, N'homestay-my-an-3', N'STAY', N'An Thượng Beach Homestay', N'Homestay thoáng mát khu phố biển An Thượng, đi bộ ra biển Mỹ Khê 3 phút.', N'Ngũ Hành Sơn, Đà Nẵng', 280000, N'Homestay', 3, NULL, N'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=600&q=80', 1, '2026-11-27 15:38:56.080', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (5, N'homestay-sea-breeze-3', N'STAY', N'Sơn Trà Sea Breeze Homestay', N'Homestay gần bãi biển Phước Mỹ và bán đảo Sơn Trà, không gian ấm cúng.', N'Sơn Trà, Đà Nẵng', 320000, N'Homestay', 3, NULL, N'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=600&q=80', 1, '2026-11-27 15:38:56.085', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (6, N'homestay-beach-4', N'STAY', N'Mỹ Khê Boho Chic Homestay', N'Homestay phong cách Bohemian sát biển Mỹ Khê, góc sống ảo cực chất.', N'Sơn Trà, Đà Nẵng', 350000, N'Homestay', 4, NULL, N'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=600&q=80', 1, '2026-11-27 15:38:56.090', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (7, N'homestay-han-river-4', N'STAY', N'Han River View Boutique Homestay', N'Homestay có ban công nhìn ra sông Hàn và cầu Rồng, thiết kế Indochine tinh tế.', N'Hải Châu, Đà Nẵng', 380000, N'Homestay', 4, NULL, N'https://images.unsplash.com/photo-1564013799919-ab600027ffc6?w=600&q=80', 1, '2026-11-27 15:38:56.095', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (8, N'homestay-non-nuoc-4', N'STAY', N'Non Nước Zen Garden Homestay', N'Homestay sân vườn dưới chân núi Ngũ Hành Sơn và bãi biển Non Nước.', N'Ngũ Hành Sơn, Đà Nẵng', 420000, N'Homestay', 4, NULL, N'https://images.unsplash.com/photo-1540518614846-7ede433c4ef1?w=600&q=80', 1, '2026-11-27 15:38:56.100', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (9, N'homestay-garden-5', N'STAY', N'The Lena Pool Villa & Homestay', N'Homestay cao cấp có hồ bơi nước mặn và sân vườn nhiệt đới trung tâm Hải Châu.', N'Hải Châu, Đà Nẵng', 480000, N'Homestay', 5, NULL, N'https://images.unsplash.com/photo-1580587771525-78b9dba3b914?w=600&q=80', 1, '2026-11-27 15:38:56.105', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (10, N'hotel-thanh-binh-3', N'STAY', N'Thanh Bình Central Hotel', N'Khách sạn 3 sao phổ thông khu vực trung tâm, gần sân bay và cầu Sông Hàn.', N'Thanh Khê, Đà Nẵng', 350000, N'Khách sạn', 3, NULL, N'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=600&q=80', 1, '2026-11-27 15:38:56.110', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (11, N'hotel-sea-light-3', N'STAY', N'Sea Light Beach Hotel', N'Khách sạn 3 sao khu vực biển Sơn Trà; cách bãi tắm Mỹ Khê 5 phút.', N'Sơn Trà, Đà Nẵng', 400000, N'Khách sạn', 3, NULL, N'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?w=600&q=80', 1, '2026-11-27 15:38:56.115', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (12, N'hotel-riverside-3', N'STAY', N'Riverside Boutique Hotel', N'Khách sạn boutique 3 sao gần sông Hàn; thuận tiện ngắm cầu Rồng phun lửa.', N'Hải Châu, Đà Nẵng', 450000, N'Khách sạn', 3, NULL, N'https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=600&q=80', 1, '2026-11-27 15:38:56.120', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (13, N'hotel-han-river-4', N'STAY', N'Sala Danang Beach Hotel', N'Khách sạn 4 sao sát biển Mỹ Khê với hồ bơi vô cực tầng thượng.', N'Ngũ Hành Sơn, Đà Nẵng', 650000, N'Khách sạn', 4, NULL, N'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=600&q=80', 1, '2026-11-27 15:38:56.125', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (14, N'hotel-my-khe-4', N'STAY', N'HAIAN Beach Hotel & Spa', N'Khách sạn 4 sao mặt biển Võ Nguyên Giáp, dịch vụ trà chiều và hồ bơi vô cực.', N'Ngũ Hành Sơn, Đà Nẵng', 750000, N'Khách sạn', 4, NULL, N'https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=600&q=80', 1, '2026-11-27 15:38:56.141', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (15, N'hotel-grand-5', N'STAY', N'Novotel Danang Premier Han River', N'Khách sạn 5 sao quốc tế bên bờ sông Hàn, tầm nhìn toàn cảnh thành phố.', N'Hải Châu, Đà Nẵng', 1650000, N'Khách sạn', 5, NULL, N'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=600&q=80', 1, '2026-11-27 15:38:56.146', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_ROOM');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (16, N'resort-green-3', N'STAY', N'Green Bay Sơn Trà Resort', N'Resort nghỉ dưỡng xanh mát hướng vịnh Sơn Trà.', N'Sơn Trà, Đà Nẵng', 650000, N'Resort', 3, NULL, N'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=600&q=80', 1, '2026-11-27 15:38:56.151', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (17, N'resort-ocean-4', N'STAY', N'Mercure French Village Bana Hills', N'Resort 4 sao phong cách Làng Pháp cổ kính trên đỉnh núi Bà Nà.', N'Hòa Vang, Đà Nẵng', 1550000, N'Resort', 4, NULL, N'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=600&q=80', 1, '2026-11-27 15:38:56.156', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_ROOM');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (18, N'resort-peninsula-5', N'STAY', N'Furama Resort Danang', N'Resort 5 sao di sản ẩm thực và biển Bắc Mỹ An sang trọng.', N'Ngũ Hành Sơn, Đà Nẵng', 2500000, N'Resort', 5, NULL, N'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=600&q=80', 1, '2026-11-27 15:38:56.161', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_ROOM');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (19, N'camping-son-tra-3', N'STAY', N'Hòa Bắc Eco Valley Camping & Stay', N'Khu cắm trại và bungalow sinh thái bên dòng sông Cu Đê.', N'Hòa Vang, Đà Nẵng', 250000, N'Cắm trại', 3, NULL, N'https://images.unsplash.com/photo-1478131143081-80f7f84ca84d?w=600&q=80', 1, '2026-11-27 15:38:56.166', NULL, NULL, NULL, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (20, N'banh-mi-ba-lan', N'FOOD', N'Bánh mì Bà Lan', N'Bánh mì pate chả bò đặc sản Đà Nẵng giòn rụm cho bữa sáng năng lượng.', N'62 Trưng Nữ Vương, Hải Châu, Đà Nẵng', 30000, NULL, NULL, N'BREAKFAST', N'https://images.unsplash.com/photo-1606755962773-d324e0a13086?w=600&q=80', 1, '2026-11-27 15:38:56.171', '06:00:00', '10:30:00', 30, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (21, N'bun-cha-ca-hon-sang', N'FOOD', N'Bún Chả Cá Hờn', N'Bún chả cá thu gia truyền nước dùng ngọt thanh cho bữa sáng đậm vị biển.', N'113/3 Nguyễn Chí Thanh, Hải Châu, Đà Nẵng', 45000, NULL, NULL, N'BREAKFAST', N'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=600&q=80', 1, '2026-11-27 15:38:56.176', '06:00:00', '21:00:00', 40, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (22, N'mi-quang-1a-sang', N'FOOD', N'Mì Quảng 1A Hải Phòng', N'Mì Quảng tôm thịt trứng cút truyền thống nổi tiếng bậc nhất Đà Nẵng.', N'1A Hải Phòng, Hải Châu, Đà Nẵng', 45000, NULL, NULL, N'BREAKFAST', N'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=600&q=80', 1, '2026-11-27 15:38:56.176', '06:00:00', '21:00:00', 40, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (23, N'mi-hoanh-thanh-tau-bay', N'FOOD', N'Mì Hoành Thánh Tàu Bay', N'Mì trứng tươi và hoành thánh xá xíu gia truyền hơn 50 năm.', N'215 Trần Cao Vân, Thanh Khê, Đà Nẵng', 50000, NULL, NULL, N'BREAKFAST', N'https://images.unsplash.com/photo-1555126634-323283e090fa?w=600&q=80', 1, '2026-11-27 15:38:56.181', '06:00:00', '21:00:00', 40, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (24, N'com-nieu-nha-do-trua', N'FOOD', N'Cơm Niêu Nhà Đỏ Đà Nẵng', N'Cơm niêu đập giòn ăn cùng cá bống sông Trà kho tộ và canh cua đồng.', N'86 Nguyễn Tri Phương, Thanh Khê, Đà Nẵng', 90000, NULL, NULL, N'LUNCH', N'https://images.unsplash.com/photo-1543353071-873f17a7a088?w=600&q=80', 1, '2026-11-27 15:38:56.186', '10:00:00', '21:30:00', 60, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (25, N'dac-san-tran-trua', N'FOOD', N'Đặc Sản Trần - Bánh Tráng Cuốn Thịt Heo', N'Bánh tráng phơi sương cuốn thịt heo hai đầu da và mắm nêm trứ danh.', N'04 Lê Duẩn, Hải Châu, Đà Nẵng', 115000, NULL, NULL, N'LUNCH', N'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=600&q=80', 1, '2026-11-27 15:38:56.191', '09:30:00', '22:00:00', 60, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (26, N'be-thui-cau-mong-muoi', N'FOOD', N'Bê Thui Cầu Mống Mười', N'Đặc sản bê thui rơm da giòn thịt mềm cuốn rau rừng chấm mắm cái.', N'138 Nguyễn Hữu Thọ, Cẩm Lệ, Đà Nẵng', 125000, NULL, NULL, N'LUNCH', N'https://images.unsplash.com/photo-1544025162-d76694265947?w=600&q=80', 1, '2026-11-27 15:38:56.196', '09:30:00', '22:00:00', 60, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (27, N'cao-lau-hoi-an-giao-luu', N'FOOD', N'Cao Lầu Hội An Giao Lưu', N'Cao lầu xá xíu chuẩn vị Hội An và hoành thánh chiên giòn.', N'88 Phạm Văn Đồng, Sơn Trà, Đà Nẵng', 55000, NULL, NULL, N'LUNCH', N'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=600&q=80', 1, '2026-11-27 15:38:56.196', '06:30:00', '21:30:00', 45, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (28, N'che-sau-lien-chieu', N'FOOD', N'Chè Sầu Liên Đà Nẵng', N'Chè Thái sầu riêng và tàu hũ đá cốt dừa mát lạnh cho bữa xế chiều.', N'189 Hoàng Diệu, Hải Châu, Đà Nẵng', 35000, NULL, NULL, N'SNACK', N'https://images.unsplash.com/photo-1488477181946-6428a0291777?w=600&q=80', 1, '2026-11-27 15:38:56.201', '08:00:00', '22:30:00', 35, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (29, N'banh-trang-kep-di-hoa', N'FOOD', N'Bánh Tráng Kẹp Dì Hoa', N'Bánh tráng kẹp pate trứng nướng than hồng và ốc hút cay nồng.', N'62/2A Núi Thành, Hải Châu, Đà Nẵng', 35000, NULL, NULL, N'SNACK', N'https://images.unsplash.com/photo-1565299507177-b0ac66763828?w=600&q=80', 1, '2026-11-27 15:38:56.206', '14:30:00', '22:00:00', 40, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (30, N'son-tra-marina-cafe', N'FOOD', N'Sơn Trà Marina Café & Lounge', N'Thưởng thức cà phê muối, bánh ngọt và ngắm hoàng hôn vịnh biển.', N'Hoàng Sa, Sơn Trà, Đà Nẵng', 65000, NULL, NULL, N'SNACK', N'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=600&q=80', 1, '2026-11-27 15:38:56.211', '07:00:00', '22:00:00', 60, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (31, N'banh-xeo-ba-duong', N'FOOD', N'Bánh Xèo Bà Dưỡng', N'Bánh xèo tôm thịt giòn rụm và nem lụi chấm tương gan heo đặc sản.', N'K280/23 Hoàng Diệu, Hải Châu, Đà Nẵng', 70000, NULL, NULL, N'DINNER', N'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=600&q=80', 1, '2026-11-27 15:38:56.216', '09:30:00', '21:30:00', 60, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (32, N'lau-ca-cu-song-han', N'FOOD', N'Lẩu Cá Cu Sông Hàn', N'Lẩu cá cu biển nấu măng chua cay nồng ấm bụng buổi tối bên sông Hàn.', N'158 Trần Hưng Đạo, Sơn Trà, Đà Nẵng', 150000, NULL, NULL, N'DINNER', N'https://images.unsplash.com/photo-1547592166-23ac45744acd?w=600&q=80', 1, '2026-11-27 15:38:56.221', '10:30:00', '23:00:00', 75, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (33, N'hai-san-be-man', N'FOOD', N'Hải Sản Bé Mặn Mỹ Khê', N'Hải sản tươi sống tự chọn ven biển Mỹ Khê, chip chip hấp sả và mực nướng.', N'Lô 11 Võ Nguyên Giáp, Sơn Trà, Đà Nẵng', 180000, NULL, NULL, N'DINNER', N'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=600&q=80', 1, '2026-11-27 15:38:56.226', '09:00:00', '23:30:00', 90, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (34, N'banh-canh-ruong-phuong', N'FOOD', N'Bánh Canh Ruộng Phương', N'Bánh canh cá nướng chả quẩy nóng hổi bình dân cho bữa tối nhẹ nhàng.', N'K27/03 Hà Thị Thân, Sơn Trà, Đà Nẵng', 35000, NULL, NULL, N'DINNER', N'https://images.unsplash.com/photo-1555126634-323283e090fa?w=600&q=80', 1, '2026-11-27 15:38:56.236', '14:00:00', '22:00:00', 40, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (35, N'my-khe-beach', N'ATTRACTION', N'Bãi Biển Mỹ Khê', N'Bãi biển cát trắng mịn quyến rũ bậc nhất hành tinh, miễn phí tắm biển và dạo bộ.', N'Võ Nguyên Giáp, Sơn Trà, Đà Nẵng', 0, NULL, NULL, NULL, N'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=600&q=80', 1, '2026-11-27 15:38:56.241', '05:00:00', '22:00:00', 120, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (36, N'dragon-bridge', N'ATTRACTION', N'Cầu Rồng & Cầu Tình Yêu Đà Nẵng', N'Biểu tượng kiến trúc bắc qua sông Hàn với màn trình diễn phun lửa cuối tuần.', N'Hải Châu, Đà Nẵng', 0, NULL, NULL, NULL, N'https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=600&q=80', 1, '2026-11-27 15:38:56.246', '00:00:00', '23:59:00', 60, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (37, N'linh-ung-pagoda', N'ATTRACTION', N'Bán Đảo Sơn Trà & Chùa Linh Ứng', N'Chùa Linh Ứng Bãi Bụt với tượng Phật Bà Quan Âm cao 67m hướng biển Đông.', N'Bán đảo Sơn Trà, Đà Nẵng', 0, NULL, NULL, NULL, N'https://images.unsplash.com/photo-1546587348-d12660c30c50?w=600&q=80', 1, '2026-11-27 15:38:56.251', '06:00:00', '18:30:00', 120, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (38, N'marble-mountains', N'ATTRACTION', N'Danh Thắng Ngũ Hành Sơn', N'Quần thể 5 ngọn núi đá cẩm thạch, hang động Huyền Không và làng đá Non Nước.', N'81 Huyền Trân Công Chúa, Ngũ Hành Sơn, Đà Nẵng', 40000, NULL, NULL, NULL, N'https://images.unsplash.com/photo-1528127269322-539801943592?w=600&q=80', 1, '2026-11-27 15:38:56.256', '07:00:00', '17:30:00', 120, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (39, N'cham-museum', N'ATTRACTION', N'Bảo Tàng Điêu Khắc Chăm Đà Nẵng', N'Bảo tàng lưu giữ cổ vật văn hóa Champa lớn nhất thế giới bên sông Hàn.', N'02 Đường 2 Tháng 9, Hải Châu, Đà Nẵng', 60000, NULL, NULL, NULL, N'https://images.unsplash.com/photo-1544644181-1484b3fdfc62?w=600&q=80', 1, '2026-11-27 15:38:56.266', '07:30:00', '17:00:00', 90, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (40, N'son-tra-viewpoint', N'ATTRACTION', N'Đỉnh Bàn Cờ - Bán Đảo Sơn Trà', N'Đỉnh núi cao 700m ngắm toàn cảnh thành phố và vịnh biển Đà Nẵng từ trên cao.', N'Thọ Quang, Sơn Trà, Đà Nẵng', 0, NULL, NULL, NULL, N'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=600&q=80', 1, '2026-11-27 15:38:56.271', '06:00:00', '18:00:00', 120, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (41, N'deo-hai-van', N'ATTRACTION', N'Đèo Hải Vân & Hải Vân Quan', N'Cung đường đèo ven biển hùng vĩ và di tích lịch sử Hải Vân Quan.', N'Hòa Hiệp Bắc, Liên Chiểu, Đà Nẵng', 0, NULL, NULL, NULL, N'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=600&q=80', 1, '2026-11-27 15:38:56.276', '05:30:00', '18:30:00', 150, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (42, N'suoi-hoa-eco', N'ATTRACTION', N'Khu Sinh Thái Suối Hoa Hòa Vang', N'Thác nước rừng nguyên sinh và thung lũng hoa dã ngoại mát lành.', N'Hòa Phú, Hòa Vang, Đà Nẵng', 100000, NULL, NULL, NULL, N'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=600&q=80', 1, '2026-11-27 15:38:56.281', '07:30:00', '17:30:00', 180, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (43, N'asia-park', N'ENTERTAINMENT', N'Công Viên Châu Á - Asia Park', N'Công viên giải trí và vòng quay Sun Wheel rực rỡ về đêm.', N'01 Phan Đăng Lưu, Hải Châu, Đà Nẵng', 200000, NULL, NULL, NULL, N'https://images.unsplash.com/photo-1513883049090-d0b7439799bf?w=600&q=80', 1, '2026-11-27 15:38:56.286', '15:00:00', '22:00:00', 150, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (44, N'than-tai-hot-springs', N'ENTERTAINMENT', N'Công Viên Suối Khoáng Nóng Núi Thần Tài', N'Khu nghỉ dưỡng tắm khoáng nóng, tắm bùn và công viên nước giữa núi rừng.', N'Hòa Phú, Hòa Vang, Đà Nẵng', 450000, NULL, NULL, NULL, N'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=600&q=80', 1, '2026-11-27 15:38:56.291', '08:00:00', '17:30:00', 240, NULL, NULL, NULL, NULL, N'PER_PERSON');
INSERT INTO [dbo].[itinerary_catalog_places] ([id], [slug], [kind], [name], [description], [address], [price], [accommodation_type], [stars], [meal_period], [image_url], [is_active], [created_at], [opening_time], [closing_time], [visit_duration_minutes], [latitude], [longitude], [room_type], [room_capacity], [price_basis]) VALUES (45, N'ba-na-hills', N'ATTRACTION', N'Sun World Bà Nà Hills', N'Khám phá Cầu Vàng, Làng Pháp và khu vui chơi Fantasy Park trên đỉnh Núi Chúa.', N'Hòa Ninh, Hòa Vang, Đà Nẵng', 900000, NULL, NULL, NULL, N'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=600&q=80', 1, '2026-11-27 15:38:56.296', '07:30:00', '19:00:00', 360, NULL, NULL, NULL, NULL, N'PER_PERSON');
GO
SET IDENTITY_INSERT [dbo].[itinerary_catalog_places] OFF;
GO

/****** Data for Table [dbo].[itinerary_catalog_preferences] (78 rows) ******/
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (1, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (1, N'Phiêu lưu mạo hiểm');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (2, N'Ẩm thực địa phương');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (2, N'Di sản & Văn hoá');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (3, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (3, N'Di sản & Văn hoá');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (4, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (4, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (5, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (6, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (6, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (7, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (7, N'Di sản & Văn hoá');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (8, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (8, N'Di sản & Văn hoá');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (9, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (9, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (10, N'Ẩm thực địa phương');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (11, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (12, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (12, N'Di sản & Văn hoá');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (13, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (13, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (14, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (14, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (15, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (15, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (16, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (17, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (17, N'Phiêu lưu mạo hiểm');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (18, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (18, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (19, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (19, N'Phiêu lưu mạo hiểm');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (20, N'Ẩm thực địa phương');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (21, N'Ẩm thực địa phương');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (22, N'Ẩm thực địa phương');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (23, N'Ẩm thực địa phương');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (24, N'Ẩm thực địa phương');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (24, N'Di sản & Văn hoá');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (25, N'Ẩm thực địa phương');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (26, N'Ẩm thực địa phương');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (27, N'Ẩm thực địa phương');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (27, N'Di sản & Văn hoá');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (28, N'Ẩm thực địa phương');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (29, N'Ẩm thực địa phương');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (30, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (30, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (31, N'Ẩm thực địa phương');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (32, N'Ẩm thực địa phương');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (32, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (33, N'Ẩm thực địa phương');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (33, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (34, N'Ẩm thực địa phương');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (35, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (35, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (36, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (36, N'Di sản & Văn hoá');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (37, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (37, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (37, N'Di sản & Văn hoá');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (38, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (38, N'Di sản & Văn hoá');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (38, N'Phiêu lưu mạo hiểm');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (39, N'Di sản & Văn hoá');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (40, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (40, N'Phiêu lưu mạo hiểm');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (41, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (41, N'Di sản & Văn hoá');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (41, N'Phiêu lưu mạo hiểm');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (42, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (42, N'Phiêu lưu mạo hiểm');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (43, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (43, N'Phiêu lưu mạo hiểm');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (44, N'Biển & Nghỉ dưỡng');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (44, N'Phiêu lưu mạo hiểm');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (45, N'Check-in sống ảo');
INSERT INTO [dbo].[itinerary_catalog_preferences] ([place_id], [preference]) VALUES (45, N'Phiêu lưu mạo hiểm');
GO

/****** Data for Table [dbo].[surveys] (2 rows) ******/
SET IDENTITY_INSERT [dbo].[surveys] ON;
GO
INSERT INTO [dbo].[surveys] ([survey_id], [title], [description], [target_role], [status], [created_by], [created_at], [expires_at], [survey_code], [is_deleted]) VALUES (1, N'Khảo sát trải nghiệm du lịch Đà Nẵng', N'Bộ câu hỏi chính thức của biểu mẫu DaNangGo. Không chứa phản hồi mẫu.', 'ALL', 'OPEN', NULL, '2026-11-04 14:25:11.040', NULL, 'FULL_V1', 0);
INSERT INTO [dbo].[surveys] ([survey_id], [title], [description], [target_role], [status], [created_by], [created_at], [expires_at], [survey_code], [is_deleted]) VALUES (2, N'Khảo sát nhanh trải nghiệm Đà Nẵng', N'Bộ câu hỏi chính thức của biểu mẫu DaNangGo. Không chứa phản hồi mẫu.', 'ALL', 'OPEN', NULL, '2026-11-04 14:25:11.129', NULL, 'QUICK_V1', 0);
GO
SET IDENTITY_INSERT [dbo].[surveys] OFF;
GO

/****** Data for Table [dbo].[survey_questions] (28 rows) ******/
SET IDENTITY_INSERT [dbo].[survey_questions] ON;
GO
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (1, 1, N'Mục đích chuyến đi', 'CHOICE', 1, 1, 'TRIP_PURPOSE', 'CHOICE', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (2, 1, N'Thời gian lưu trú', 'CHOICE', 1, 2, 'STAY_DURATION', 'CHOICE', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (3, 1, N'Người đồng hành', 'CHOICE', 0, 3, 'TRAVEL_COMPANION', 'CHOICE', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (4, 1, N'Tỉnh/thành hoặc quốc gia xuất phát', 'CHOICE', 1, 4, 'ORIGIN_PROVINCE', 'CHOICE', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (5, 1, N'Số lần đến Đà Nẵng', 'CHOICE', 0, 5, 'VISIT_FREQUENCY', 'CHOICE', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (6, 1, N'Kênh thông tin du lịch', 'CHOICE', 0, 6, 'INFO_CHANNELS', 'CHOICE', 7, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (7, 1, N'Các khoản chi tiêu lớn nhất', 'CHOICE', 0, 7, 'TOP_EXPENSES', 'CHOICE', 3, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (8, 1, N'Vấn đề gặp trong chuyến đi', 'CHOICE', 0, 8, 'ISSUES_FACED', 'CHOICE', 8, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (9, 1, N'Nhóm tuổi', 'CHOICE', 0, 9, 'AGE_GROUP', 'CHOICE', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (10, 1, N'Tính năng DaNangGo hữu ích nhất', 'CHOICE', 0, 10, 'DANANGGO_FEATURE', 'CHOICE', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (11, 1, N'Độ sát thực tế của lịch trình', 'CHOICE', 0, 11, 'DANANGGO_ACCURACY', 'CHOICE', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (12, 1, N'Ngân sách mỗi người mỗi ngày (VND)', 'TEXT', 0, 12, 'DAILY_BUDGET', 'NUMBER', 1, 500000, 10000000);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (13, 1, N'Mức hài lòng tổng thể', 'RATING', 1, 13, 'OVERALL_SATISFACTION', 'RATING', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (14, 1, N'Mức sẵn sàng giới thiệu (0–10)', 'TEXT', 1, 14, 'NPS_SCORE', 'NUMBER', 1, 0, 10);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (15, 1, N'Góp ý về trải nghiệm du lịch Đà Nẵng', 'TEXT', 0, 15, 'FEEDBACK_TEXT', 'TEXT', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (16, 1, N'Cơ sở lưu trú', 'RATING', 0, 16, 'EXP_ACCOMMODATION', 'RATING', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (17, 1, N'Ẩm thực & Nhà hàng', 'RATING', 0, 17, 'EXP_FOOD', 'RATING', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (18, 1, N'Điểm tham quan', 'RATING', 0, 18, 'EXP_ATTRACTIONS', 'RATING', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (19, 1, N'Di chuyển & Giao thông', 'RATING', 0, 19, 'EXP_TRANSPORTATION', 'RATING', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (20, 1, N'An ninh & An toàn', 'RATING', 0, 20, 'EXP_SAFETY', 'RATING', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (21, 1, N'Vệ sinh môi trường', 'RATING', 0, 21, 'EXP_CLEANLINESS', 'RATING', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (22, 1, N'Giá cả hợp lý & Minh bạch', 'RATING', 0, 22, 'EXP_PRICING', 'RATING', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (23, 1, N'Thái độ phục vụ & Sự thân thiện', 'RATING', 0, 23, 'EXP_HOSPITALITY', 'RATING', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (24, 2, N'Mức hài lòng tổng thể', 'RATING', 1, 1, 'OVERALL_SATISFACTION', 'RATING', 1, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (25, 2, N'Điều yêu thích ở Đà Nẵng', 'CHOICE', 0, 2, 'BEST_LIKES', 'CHOICE', 8, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (26, 2, N'Điều cần cải thiện', 'CHOICE', 0, 3, 'IMPROVEMENTS', 'CHOICE', 8, NULL, NULL);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (27, 2, N'Mức sẵn sàng giới thiệu (0–10)', 'TEXT', 1, 4, 'NPS_SCORE', 'NUMBER', 1, 0, 10);
INSERT INTO [dbo].[survey_questions] ([question_id], [survey_id], [content], [question_type], [is_required], [sort_order], [question_code], [answer_kind], [max_choices], [min_number], [max_number]) VALUES (28, 2, N'Góp ý nhanh về trải nghiệm du lịch Đà Nẵng', 'TEXT', 0, 5, 'FEEDBACK_TEXT', 'TEXT', 1, NULL, NULL);
GO
SET IDENTITY_INSERT [dbo].[survey_questions] OFF;
GO

/****** Data for Table [dbo].[survey_question_options] (128 rows) ******/
SET IDENTITY_INSERT [dbo].[survey_question_options] ON;
GO
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (1, 1, N'Nghỉ dưỡng & Thư giãn', 1, 'leisure');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (2, 1, N'Khám phá ẩm thực & Văn hóa', 2, 'food_culture');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (3, 1, N'Công tác & Hội nghị', 3, 'business');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (4, 1, N'Thăm người thân & Bạn bè', 4, 'visiting');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (5, 1, N'Phượt & Trải nghiệm', 5, 'backpacking');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (6, 1, N'Mục đích khác', 6, 'other');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (7, 2, N'1 - 2 ngày', 1, '1-2');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (8, 2, N'3 - 4 ngày', 2, '3-4');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (9, 2, N'5 - 7 ngày', 3, '5-7');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (10, 2, N'Trên 7 ngày', 4, 'gt-7');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (11, 3, N'Một mình', 1, 'solo');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (12, 3, N'Cặp đôi / Bạn đời', 2, 'couple');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (13, 3, N'Gia đình', 3, 'family');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (14, 3, N'Nhóm bạn / Đồng nghiệp', 4, 'friends');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (15, 4, N'Khách quốc tế (International Tourist)', 1, 'QUOC_TE');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (16, 4, N'Đà Nẵng', 2, 'DA_NANG');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (17, 4, N'Quảng Nam', 3, 'QUANG_NAM');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (18, 4, N'Thừa Thiên Huế', 4, 'THUA_THIEN_HUE');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (19, 4, N'Quảng Ngãi', 5, 'QUANG_NGAI');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (20, 4, N'Bình Định', 6, 'BINH_DINH');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (21, 4, N'Khánh Hòa', 7, 'KHANH_HOA');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (22, 4, N'Quảng Trị', 8, 'QUANG_TRI');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (23, 4, N'Quảng Bình', 9, 'QUANG_BINH');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (24, 4, N'Hà Tĩnh', 10, 'HA_TINH');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (25, 4, N'Nghệ An', 11, 'NGHE_AN');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (26, 4, N'Thanh Hóa', 12, 'THANH_HOA');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (27, 4, N'Phú Yên', 13, 'PHU_YEN');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (28, 4, N'Ninh Thuận', 14, 'NINH_THUAN');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (29, 4, N'Bình Thuận', 15, 'BINH_THUAN');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (30, 4, N'Kon Tum', 16, 'KON_TUM');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (31, 4, N'Gia Lai', 17, 'GIA_LAI');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (32, 4, N'Đắk Lắk', 18, 'DAK_LAK');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (33, 4, N'Đắk Nông', 19, 'DAK_NONG');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (34, 4, N'Lâm Đồng', 20, 'LAM_DONG');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (35, 4, N'Hà Nội', 21, 'HA_NOI');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (36, 4, N'Hải Phòng', 22, 'HAI_PHONG');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (37, 4, N'Quảng Ninh', 23, 'QUANG_NINH');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (38, 4, N'Bắc Ninh', 24, 'BAC_NINH');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (39, 4, N'Hải Dương', 25, 'HAI_DUONG');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (40, 4, N'Hưng Yên', 26, 'HUNG_YEN');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (41, 4, N'Nam Định', 27, 'NAM_DINH');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (42, 4, N'Ninh Bình', 28, 'NINH_BINH');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (43, 4, N'Thái Bình', 29, 'THAI_BINH');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (44, 4, N'Vĩnh Phúc', 30, 'VINH_PHUC');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (45, 4, N'Hà Nam', 31, 'HA_NAM');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (46, 4, N'Bắc Giang', 32, 'BAC_GIANG');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (47, 4, N'Phú Thọ', 33, 'PHU_THO');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (48, 4, N'Thái Nguyên', 34, 'THAI_NGUYEN');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (49, 4, N'Lạng Sơn', 35, 'LANG_SON');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (50, 4, N'Lào Cai', 36, 'LAO_CAI');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (51, 4, N'Yên Bái', 37, 'YEN_BAI');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (52, 4, N'Tuyên Quang', 38, 'TUYEN_QUANG');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (53, 4, N'Hà Giang', 39, 'HA_GIANG');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (54, 4, N'Cao Bằng', 40, 'CAO_BANG');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (55, 4, N'Bắc Kạn', 41, 'BAC_KAN');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (56, 4, N'Hòa Bình', 42, 'HOA_BINH');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (57, 4, N'Sơn La', 43, 'SON_LA');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (58, 4, N'Điện Biên', 44, 'DIEN_BIEN');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (59, 4, N'Lai Châu', 45, 'LAI_CHAU');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (60, 4, N'TP. Hồ Chí Minh', 46, 'TP_HCM');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (61, 4, N'Cần Thơ', 47, 'CAN_THO');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (62, 4, N'Bình Dương', 48, 'BINH_DUONG');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (63, 4, N'Đồng Nai', 49, 'DONG_NAI');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (64, 4, N'Bà Rịa - Vũng Tàu', 50, 'BA_RIA_VUNG_TAU');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (65, 4, N'Long An', 51, 'LONG_AN');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (66, 4, N'Tiền Giang', 52, 'TIEN_GIANG');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (67, 4, N'Bến Tre', 53, 'BEN_TRE');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (68, 4, N'Trà Vinh', 54, 'TRA_VINH');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (69, 4, N'Vĩnh Long', 55, 'VINH_LONG');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (70, 4, N'Đồng Tháp', 56, 'DONG_THAP');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (71, 4, N'An Giang', 57, 'AN_GIANG');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (72, 4, N'Kiên Giang', 58, 'KIEN_GIANG');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (73, 4, N'Hậu Giang', 59, 'HAU_GIANG');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (74, 4, N'Sóc Trăng', 60, 'SOC_TRANG');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (75, 4, N'Bạc Liêu', 61, 'BAC_LIEU');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (76, 4, N'Cà Mau', 62, 'CA_MAU');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (77, 4, N'Tây Ninh', 63, 'TAY_NINH');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (78, 4, N'Bình Phước', 64, 'BINH_PHUOC');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (79, 5, N'Lần đầu tiên', 1, 'first_time');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (80, 5, N'Đã đến 2 – 3 lần', 2, 'returned_2_3');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (81, 5, N'Du khách thân thiết (> 3 lần)', 3, 'loyal');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (82, 6, N'Mạng xã hội (Facebook, TikTok, Instagram)', 1, 'social_media');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (83, 6, N'Bạn bè, người thân giới thiệu', 2, 'friends_family');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (84, 6, N'Ứng dụng / Website DaNangGo', 3, 'dananggo');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (85, 6, N'Báo chí, truyền hình, blog du lịch', 4, 'travel_news');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (86, 6, N'Công ty lữ hành, đại lý tour', 5, 'travel_agency');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (87, 6, N'Tìm kiếm Google / Bản đồ', 6, 'search_engine');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (88, 6, N'Kênh khác', 7, 'other');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (89, 7, N'Khách sạn / Resort lưu trú', 1, 'stay');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (90, 7, N'Ẩm thực & Quán ăn địa phương', 2, 'food');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (91, 7, N'Vé tham quan & Vui chơi', 3, 'attractions');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (92, 7, N'Mua sắm quà đặc sản', 4, 'shopping');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (93, 7, N'Di chuyển nội thành (Taxi/Thuê xe)', 5, 'transport');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (94, 7, N'Tour trọn gói / Hướng dẫn viên', 6, 'tours');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (95, 8, N'✨ Chuyến đi rất tốt, không gặp vấn đề nào', 1, 'none');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (96, 8, N'Giá cả dịch vụ còn cao / chưa rõ ràng', 2, 'pricing');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (97, 8, N'Kẹt xe / thiếu chỗ đỗ ô tô giờ cao điểm', 3, 'traffic');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (98, 8, N'Vệ sinh / rác thải ở một số khu vực', 4, 'litter');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (99, 8, N'Thái độ phục vụ chưa niềm nở', 5, 'service');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (100, 8, N'Thời tiết mưa gió / nắng gắt ảnh hưởng lịch trình', 6, 'weather');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (101, 8, N'Thiếu biển chỉ dẫn / thông tin du lịch chi tiết', 7, 'info');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (102, 8, N'Các điểm nổi tiếng quá đông đúc', 8, 'crowd');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (103, 9, N'Dưới 18 tuổi', 1, 'u18');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (104, 9, N'18 – 24 tuổi', 2, '18_24');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (105, 9, N'25 – 34 tuổi', 3, '25_34');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (106, 9, N'35 – 50 tuổi', 4, '35_50');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (107, 9, N'Trên 50 tuổi', 5, 'gt50');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (108, 9, N'Không muốn nói', 6, 'prefer_not_to_say');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (109, 10, N'Tự động lên lịch trình cá nhân hóa', 1, 'planner');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (110, 10, N'Khám phá quán ăn & đặc sản địa phương', 2, 'food_directory');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (111, 10, N'Bản đồ tương tác chỉ đường tối ưu', 3, 'interactive_map');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (112, 10, N'Trợ lý AI tư vấn điểm đến', 4, 'ai_advisor');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (113, 10, N'Ưu đãi thẻ thành viên VIP', 5, 'vip_offers');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (114, 11, N'Rất sát thực tế (thời gian di chuyển chuẩn, hợp lý)', 1, 'very_accurate');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (115, 11, N'Khá sát thực tế (chỉ cần điều chỉnh chút ít)', 2, 'fairly_accurate');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (116, 11, N'Cần cải thiện (khoảng cách hoặc thời gian chưa chuẩn)', 3, 'needs_improvement');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (117, 25, N'Biển đẹp & sạch sẽ', 1, 'beach');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (118, 25, N'Ẩm thực phong phú, giá hợp lý', 2, 'food');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (119, 25, N'Người dân thân thiện, nhiệt tình', 3, 'people');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (120, 25, N'An ninh trật tự rất tốt', 4, 'safety');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (121, 25, N'Cảnh quan Bà Nà, Sơn Trà, Cầu Rồng', 5, 'scenery');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (122, 25, N'Ứng dụng DaNangGo tiện dụng', 6, 'app');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (123, 26, N'Giảm ùn tắc khu vực trung tâm', 1, 'traffic');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (124, 26, N'Tăng bãi đỗ xe ô tô tại điểm du lịch', 2, 'parking');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (125, 26, N'Phát triển thêm hoạt động giải trí đêm', 3, 'nightlife');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (126, 26, N'Thêm thùng rác và nhà vệ sinh công cộng', 4, 'waste_bins');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (127, 26, N'Mở rộng điểm phát Wi-Fi miễn phí', 5, 'wifi');
INSERT INTO [dbo].[survey_question_options] ([option_id], [question_id], [option_text], [sort_order], [option_code]) VALUES (128, 26, N'Thêm biển chỉ dẫn đa ngôn ngữ', 6, 'signage');
GO
SET IDENTITY_INSERT [dbo].[survey_question_options] OFF;
GO

/****** Data for Table [dbo].[survey_responses] (6 rows) ******/
SET IDENTITY_INSERT [dbo].[survey_responses] ON;
GO
INSERT INTO [dbo].[survey_responses] ([response_id], [survey_id], [user_id], [place_id], [itinerary_id], [status], [sent_at], [submitted_at], [request_id], [payload_hash], [consent_agreed]) VALUES (9, 1, NULL, NULL, NULL, 'SUBMITTED', '2026-11-05 11:53:48.981', '2026-11-05 11:53:48.981', 'FCF32B06-57AC-415A-975E-EF4112EC3B91', 'adc25eb5ed4245c1344f1f9491cbfb167924d86244ab18d4dcc9beb47a0b482a', 1);
INSERT INTO [dbo].[survey_responses] ([response_id], [survey_id], [user_id], [place_id], [itinerary_id], [status], [sent_at], [submitted_at], [request_id], [payload_hash], [consent_agreed]) VALUES (18, 1, NULL, NULL, NULL, 'SUBMITTED', '2026-11-17 07:02:58.793', '2026-11-17 07:02:58.793', '52DFB020-0D9D-4896-ACD6-C023F3AB2591', 'aaa82b5a2a5afb6a6898f2abe085b44ad5b502e82be074d3e214ef6d248800c5', 1);
INSERT INTO [dbo].[survey_responses] ([response_id], [survey_id], [user_id], [place_id], [itinerary_id], [status], [sent_at], [submitted_at], [request_id], [payload_hash], [consent_agreed]) VALUES (23, 1, NULL, NULL, NULL, 'SUBMITTED', '2026-11-17 07:37:53.079', '2026-11-17 07:37:53.079', '1BF82C56-C998-48AA-B2B6-20D36909D986', '7c713c3dc95dee299811f3916851043d3a39dd94dd5086af3ea44a6374bbe2e7', 1);
INSERT INTO [dbo].[survey_responses] ([response_id], [survey_id], [user_id], [place_id], [itinerary_id], [status], [sent_at], [submitted_at], [request_id], [payload_hash], [consent_agreed]) VALUES (24, 1, NULL, NULL, NULL, 'SUBMITTED', '2026-11-17 11:31:00.372', '2026-11-17 11:31:00.372', '8E62BD3C-544F-4206-960E-61910867036D', 'f1e25ef18e5305f1653e0b43258fce72de5f4ceb3bce376c4b40fd56522766a4', 1);
INSERT INTO [dbo].[survey_responses] ([response_id], [survey_id], [user_id], [place_id], [itinerary_id], [status], [sent_at], [submitted_at], [request_id], [payload_hash], [consent_agreed]) VALUES (25, 1, NULL, NULL, NULL, 'SUBMITTED', '2026-11-17 11:33:44.605', '2026-11-17 11:33:44.605', 'B71931C2-3895-40A5-B614-CA7D10E37653', '3bbd6bc09fbac682ec5fb896ae9aa06444f08fa4c5a68050ae51f16705f6d343', 1);
INSERT INTO [dbo].[survey_responses] ([response_id], [survey_id], [user_id], [place_id], [itinerary_id], [status], [sent_at], [submitted_at], [request_id], [payload_hash], [consent_agreed]) VALUES (26, 1, NULL, NULL, NULL, 'SUBMITTED', '2026-11-19 11:26:27.812', '2026-11-19 11:26:27.812', '56A188BF-1091-48DB-A65D-247463DBE533', 'aaa82b5a2a5afb6a6898f2abe085b44ad5b502e82be074d3e214ef6d248800c5', 1);
GO
SET IDENTITY_INSERT [dbo].[survey_responses] OFF;
GO

/****** Data for Table [dbo].[survey_answers] (68 rows) ******/
SET IDENTITY_INSERT [dbo].[survey_answers] ON;
GO
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (33, 9, 1, 1, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (34, 9, 2, 7, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (35, 9, 3, 11, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (36, 9, 4, 16, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (37, 9, 5, 81, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (38, 9, 6, 82, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (39, 9, 12, NULL, NULL, NULL, 3000000);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (40, 9, 7, 89, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (41, 9, 13, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (42, 9, 14, NULL, NULL, NULL, 10);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (43, 9, 8, 96, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (44, 9, 15, NULL, N'rất tốt', NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (45, 9, 16, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (46, 9, 17, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (47, 9, 18, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (48, 9, 19, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (49, 9, 20, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (50, 9, 21, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (51, 9, 22, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (52, 9, 23, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (53, 9, 9, 104, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (54, 9, 10, 110, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (55, 9, 11, 114, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (100, 18, 1, 1, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (101, 18, 2, 7, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (102, 18, 4, 16, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (103, 18, 13, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (104, 18, 14, NULL, NULL, NULL, 10);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (105, 18, 16, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (106, 18, 17, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (107, 18, 18, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (108, 18, 22, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (131, 23, 1, 1, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (132, 23, 2, 9, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (133, 23, 4, 17, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (134, 23, 13, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (135, 23, 14, NULL, NULL, NULL, 10);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (136, 23, 16, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (137, 23, 17, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (138, 23, 18, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (139, 23, 22, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (140, 24, 1, 1, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (141, 24, 2, 7, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (142, 24, 4, 16, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (143, 24, 13, NULL, NULL, 4, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (144, 24, 14, NULL, NULL, NULL, 9);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (145, 24, 16, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (146, 24, 17, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (147, 24, 18, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (148, 24, 22, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (149, 25, 1, 1, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (150, 25, 2, 7, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (151, 25, 4, 18, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (152, 25, 13, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (153, 25, 14, NULL, NULL, NULL, 10);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (154, 25, 16, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (155, 25, 17, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (156, 25, 18, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (157, 25, 22, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (158, 26, 1, 1, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (159, 26, 2, 7, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (160, 26, 4, 16, NULL, NULL, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (161, 26, 13, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (162, 26, 14, NULL, NULL, NULL, 10);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (163, 26, 16, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (164, 26, 17, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (165, 26, 18, NULL, NULL, 5, NULL);
INSERT INTO [dbo].[survey_answers] ([answer_id], [response_id], [question_id], [option_id], [answer_text], [answer_score], [answer_number]) VALUES (166, 26, 22, NULL, NULL, 5, NULL);
GO
SET IDENTITY_INSERT [dbo].[survey_answers] OFF;
GO

/****** Data for Table [dbo].[events] (9 rows) ******/
SET IDENTITY_INSERT [dbo].[events] ON;
GO
INSERT INTO [dbo].[events] ([event_id], [slug], [title], [cover_image], [short_description], [description], [category], [start_time], [end_time], [is_all_day], [place_id], [location_name], [address], [district], [latitude], [longitude], [ticket_type], [ticket_price_display], [ticket_url], [registration_deadline], [organizer_name], [organizer_contact], [source_url], [is_featured], [status], [reschedule_notice], [created_by], [created_at], [updated_at]) VALUES (1, 'le-hoi-am-thuc-va-bia-thu-cong-song-han', N'Lễ Hội Ẩm Thực & Bia Thủ Công Bên Bờ Sông Hàn 2026', N'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=1600&q=90&auto=format&fit=crop', N'Hơn 60 gian hàng đặc sản miền Trung, bia thủ công Đà Nẵng và trình diễn âm nhạc đường phố sôi động suốt 3 ngày cuối tuần.', N'Lễ hội Ẩm thực & Bia Thủ công Bên Bờ Sông Hàn quy tụ hơn 60 gian hàng ẩm thực đặc sắc từ Mì Quảng, Bánh xèo tôm nhảy, Hải sản nướng đến các dòng bia thủ công ủ lạnh đặc trưng của Đà Nẵng.

Chương trình chi tiết:
• 16:30 – 18:30: Khai mở khu phố ẩm thực & trải nghiệm làm bánh dân gian.
• 18:30 – 20:30: Giao lưu Acoustic & DJ Sunset bên bờ Đông Cầu Rồng.
• 21:00 – 21:15: Cùng thưởng thức màn trình diễn Cầu Rồng phun lửa và phun nước từ vị trí đẹp nhất.
• 21:15 – 22:30: Đêm nhạc hội vũ điệu ánh sáng Sông Hàn.', 'FOOD', '2026-11-18 16:30:00.000', '2026-11-22 22:30:00.000', 0, NULL, N'Công viên Bờ Đông Cầu Rồng', N'Đường Trần Hưng Đạo, Phường An Hải Tây', N'Sơn Trà', 16.0611, 108.2295, 'FREE_OPEN', N'Miễn phí vào cổng', NULL, NULL, N'Trung tâm Xúc tiến Du lịch Đà Nẵng', N'0236 386 3595 · danangfantasticity@danang.gov.vn', N'https://danangfantasticity.com', 1, 'PUBLISHED', NULL, NULL, '2026-11-18 01:47:16.330', '2026-11-18 01:47:16.330');
INSERT INTO [dbo].[events] ([event_id], [slug], [title], [cover_image], [short_description], [description], [category], [start_time], [end_time], [is_all_day], [place_id], [location_name], [address], [district], [latitude], [longitude], [ticket_type], [ticket_price_display], [ticket_url], [registration_deadline], [organizer_name], [organizer_contact], [source_url], [is_featured], [status], [reschedule_notice], [created_by], [created_at], [updated_at]) VALUES (2, 'workshop-lam-den-long-va-gom-thu-cong-apec', N'Workshop Làm Đèn Lồng Truyền Thống & Vẽ Gốm Tại Công Viên APEC', N'https://images.unsplash.com/photo-1513519245088-0e12902e5a38?w=1600&q=90&auto=format&fit=crop', N'Trải nghiệm tự tay làm đèn lồng tre lụa và vẽ gốm thủ công cùng các nghệ nhân làng nghề ngay tại không gian mái vòm Công viên APEC.', N'Buổi workshop dành cho du khách và các gia đình yêu thích nghệ thuật thủ công truyền thống miền Trung. Dưới sự hướng dẫn trực tiếp của các nghệ nhân, mỗi người tham dự sẽ tự tay hoàn thiện một chiếc đèn lồng lụa gấp gọn để mang về làm quà lưu niệm.', 'WORKSHOP', '2026-11-21 08:30:00.000', '2026-11-21 11:30:00.000', 0, NULL, N'Công viên APEC Đà Nẵng', N'Đường 2 Tháng 9, Phường Bình Hiên', N'Hải Châu', 16.0598, 108.2236, 'FREE_REGISTRATION', N'Miễn phí (Giới hạn 40 suất)', N'https://danangfantasticity.com/dang-ky-workshop-apec', '2026-11-20 20:00:00.000', N'CLB Nghệ nhân Trẻ Đà Nẵng & Không gian Sáng tạo APEC', N'0905 888 123 · workshop.apec@dananggo.vn', N'https://danangfantasticity.com', 1, 'PUBLISHED', NULL, NULL, '2026-11-18 01:47:16.340', '2026-11-18 01:47:16.340');
INSERT INTO [dbo].[events] ([event_id], [slug], [title], [cover_image], [short_description], [description], [category], [start_time], [end_time], [is_all_day], [place_id], [location_name], [address], [district], [latitude], [longitude], [ticket_type], [ticket_price_display], [ticket_url], [registration_deadline], [organizer_name], [organizer_contact], [source_url], [is_featured], [status], [reschedule_notice], [created_by], [created_at], [updated_at]) VALUES (3, 'dem-nhac-acoustic-sunset-bien-my-khe', N'Đêm Nhạc Acoustic Sunset & Giao Hưởng Biển Mỹ Khê — Live Concert', N'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=1600&q=90&auto=format&fit=crop', N'Đắm mình trong giai điệu Acoustic và Indie lãng mạn lúc hoàng hôn ngay trên bãi cát trắng mịn của biển Mỹ Khê.', N'Đêm nhạc ngoài trời kết hợp sân khấu ánh sáng nghệ thuật trên bờ biển Mỹ Khê. Sự kiện mang đến hơn 20 ca khúc Pop Ballad, Indie và Tropical Chill cùng dàn nhạc sống và các nghệ sĩ khách mời được yêu thích.', 'MUSIC', '2026-11-22 17:00:00.000', '2026-11-22 21:30:00.000', 0, NULL, N'Quảng trường Công viên Biển Đông — Bãi biển Mỹ Khê', N'Đường Võ Nguyên Giáp, Phường Phước Mỹ', N'Sơn Trà', 16.0702, 108.2465, 'PAID', N'250.000đ – 550.000đ', N'https://ticketbox.vn/danang-sunset-concert', '2026-11-22 16:00:00.000', N'Danang Beach Music Live', N'1900 6400 · booking@danangbeachlive.vn', N'https://danangfantasticity.com', 1, 'PUBLISHED', NULL, NULL, '2026-11-18 01:47:16.340', '2026-11-18 01:47:16.340');
INSERT INTO [dbo].[events] ([event_id], [slug], [title], [cover_image], [short_description], [description], [category], [start_time], [end_time], [is_all_day], [place_id], [location_name], [address], [district], [latitude], [longitude], [ticket_type], [ticket_price_display], [ticket_url], [registration_deadline], [organizer_name], [organizer_contact], [source_url], [is_featured], [status], [reschedule_notice], [created_by], [created_at], [updated_at]) VALUES (4, 'trien-lam-nghe-thuat-anh-sang-di-san-cham-pa', N'Triển Lãm Nghệ Thuật Ánh Sáng 3D & Di Sản Văn Hóa Chăm Pa', N'https://images.unsplash.com/photo-1544644181-1484b3fdfc62?w=1600&q=90&auto=format&fit=crop', N'Sự kiện kéo dài 7 ngày tái hiện các tháp cổ và cổ vật Chăm Pa bằng công nghệ trình chiếu 3D Mapping hiện đại.', N'Triển lãm chuyên đề kéo dài xuyên suốt tuần lễ văn hóa tại Bảo tàng Điêu khắc Chăm Đà Nẵng.', 'EXHIBITION', '2026-11-16 08:00:00.000', '2026-11-23 21:00:00.000', 1, NULL, N'Bảo tàng Điêu khắc Chăm Đà Nẵng', N'Số 02 Đường 2 Tháng 9, Phường Bình Hiên', N'Hải Châu', 16.0604, 108.2233, 'PAID', N'60.000đ / người', N'https://chammuseum.vn/dat-ve-trien-lam', NULL, N'Bảo tàng Điêu khắc Chăm Đà Nẵng', N'0236 357 2935 · chammuseum@danang.gov.vn', N'https://chammuseum.vn', 0, 'PUBLISHED', NULL, NULL, '2026-11-18 01:47:16.345', '2026-11-18 01:47:16.345');
INSERT INTO [dbo].[events] ([event_id], [slug], [title], [cover_image], [short_description], [description], [category], [start_time], [end_time], [is_all_day], [place_id], [location_name], [address], [district], [latitude], [longitude], [ticket_type], [ticket_price_display], [ticket_url], [registration_deadline], [organizer_name], [organizer_contact], [source_url], [is_featured], [status], [reschedule_notice], [created_by], [created_at], [updated_at]) VALUES (5, 'giai-chay-marathon-cung-duong-bien-son-tra', N'Giải Chạy Marathon Cung Đường Biển Sơn Trà — Danang Sunrise Run', N'https://images.unsplash.com/photo-1452626038306-9aae5e071dd3?w=1600&q=90&auto=format&fit=crop', N'Chinh phục cung đường ven biển Hoàng Sa – Bán đảo Sơn Trà đón bình minh với các cự ly 5km, 10km và 21km.', N'Danang Sunrise Run đưa các vận động viên băng qua cung đường ven biển đẹp nhất Đà Nẵng, xuất phát từ Công viên Biển Đông hướng lên Chùa Linh Ứng — Bán đảo Sơn Trà.', 'SPORTS', '2026-11-23 05:00:00.000', '2026-11-23 09:30:00.000', 0, NULL, N'Cung đường Hoàng Sa — Bán đảo Sơn Trà', N'Đường Hoàng Sa, Phường Thọ Quang', N'Sơn Trà', 16.1003, 108.2778, 'FREE_REGISTRATION', N'Miễn phí đăng ký BIB chạy phong trào', N'https://danangfantasticity.com/dang-ky-sunrise-run', '2026-11-22 18:00:00.000', N'Liên đoàn Điền kinh & Cộng đồng Runner Đà Nẵng', N'0236 382 1234 · sunriserun@dananggo.vn', N'https://danangfantasticity.com', 0, 'RESCHEDULED', N'Thông báo đổi lịch: Do dự báo có mưa rào vào rạng sáng Thứ Bảy, Ban tổ chức quyết định dời lịch xuất phát từ Thứ Bảy sang 05:00 sáng Thứ Hai đầu tuần để đảm bảo mặt đường khô ráo và an toàn tuyệt đối cho người tham gia.', NULL, '2026-11-18 01:47:16.345', '2026-11-18 01:47:16.345');
INSERT INTO [dbo].[events] ([event_id], [slug], [title], [cover_image], [short_description], [description], [category], [start_time], [end_time], [is_all_day], [place_id], [location_name], [address], [district], [latitude], [longitude], [ticket_type], [ticket_price_display], [ticket_url], [registration_deadline], [organizer_name], [organizer_contact], [source_url], [is_featured], [status], [reschedule_notice], [created_by], [created_at], [updated_at]) VALUES (6, 'ngay-hoi-gia-dinh-va-tha-dieu-nghe-thuat', N'Ngày Hội Gia Đình & Trình Diễn Diều Khổng Lồ Trên Biển 2026', N'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1600&q=90&auto=format&fit=crop', N'Không gian vui chơi cuối tuần cho bé và gia đình với hơn 50 cánh diều nghệ thuật khổng lồ và khu trò chơi cát.', N'Sự kiện quy tụ các câu lạc bộ diều nghệ thuật với những cánh diều mô phỏng sinh vật biển dài hơn 15m bay lượn trên bầu trời Đà Nẵng.', 'FAMILY', '2026-11-28 15:00:00.000', '2026-11-29 18:30:00.000', 0, NULL, N'Bãi biển Phạm Văn Đồng', N'Ngã ba Phạm Văn Đồng – Võ Nguyên Giáp', N'Sơn Trà', 16.0715, 108.2452, 'FREE_REGISTRATION', N'Miễn phí cho gia đình đăng ký trước', N'https://danangfantasticity.com/ngay-hoi-gia-dinh', '2026-11-26 18:00:00.000', N'Cộng đồng Gia đình Trẻ Đà Nẵng', N'0914 222 333 · familyfest@dananggo.vn', N'https://danangfantasticity.com', 0, 'POSTPONED', N'Thông báo tạm hoãn: Sự kiện tạm thời hoãn tổ chức để nâng cấp khu vực sân bãi và kiểm tra an toàn gió biển. Cổng đăng ký tạm đóng và thời gian tổ chức mới sẽ được thông báo sớm nhất.', NULL, '2026-11-18 01:47:16.350', '2026-11-18 01:47:16.350');
INSERT INTO [dbo].[events] ([event_id], [slug], [title], [cover_image], [short_description], [description], [category], [start_time], [end_time], [is_all_day], [place_id], [location_name], [address], [district], [latitude], [longitude], [ticket_type], [ticket_price_display], [ticket_url], [registration_deadline], [organizer_name], [organizer_contact], [source_url], [is_featured], [status], [reschedule_notice], [created_by], [created_at], [updated_at]) VALUES (7, 'le-hoi-phao-hoa-va-trinh-dien-anh-sang-ba-na', N'Lễ Hội Hóa Trang Carnival & Vũ Hội Ánh Sáng Sun World Bà Nà Hills', N'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=1600&q=90&auto=format&fit=crop', N'Đoàn diễu hành Carnival rực rỡ sắc màu châu Âu tại Quảng trường Nhật Thực và Làng Pháp trên đỉnh Bà Nà.', N'Thưởng thức lễ hội Carnival quy mô lớn với sự tham gia của hơn 100 nghệ sĩ quốc tế tại Làng Pháp và Quảng trường Nhật Thực.', 'FESTIVAL', '2026-11-21 10:00:00.000', '2026-11-22 16:30:00.000', 0, NULL, N'Sun World Bà Nà Hills', N'Thôn An Sơn, Xã Hòa Ninh', N'Hòa Vang', 15.9977, 107.9881, 'PAID', N'Từ 600.000đ (Theo vé cáp treo)', N'https://sunworld.vn/ba-na-hills', NULL, N'Sun World Bà Nà Hills', N'0236 374 9888 · banahills@sunworld.vn', N'https://sunworld.vn/ba-na-hills', 1, 'PUBLISHED', NULL, NULL, '2026-11-18 01:47:16.355', '2026-11-18 01:47:16.355');
INSERT INTO [dbo].[events] ([event_id], [slug], [title], [cover_image], [short_description], [description], [category], [start_time], [end_time], [is_all_day], [place_id], [location_name], [address], [district], [latitude], [longitude], [ticket_type], [ticket_price_display], [ticket_url], [registration_deadline], [organizer_name], [organizer_contact], [source_url], [is_featured], [status], [reschedule_notice], [created_by], [created_at], [updated_at]) VALUES (8, 'workshop-nhiep-anh-san-may-dinh-ban-co-da-huy', N'Workshop Nhiếp Ảnh Đường Phố & Săn Mây Bình Minh Đỉnh Bàn Cờ', N'https://images.unsplash.com/photo-1570789210967-2cac24afeb00?w=1600&q=90&auto=format&fit=crop', N'Buổi thực hành chụp ảnh phong cảnh bình minh trên đỉnh Bàn Cờ — Bán đảo Sơn Trà (Sự kiện đã hủy).', N'Chương trình dự kiến tổ chức cho các thành viên yêu thích nhiếp ảnh phong cảnh cùng nhau đón bình minh trên Đỉnh Bàn Cờ.', 'WORKSHOP', '2026-11-21 05:00:00.000', '2026-11-21 08:30:00.000', 0, NULL, N'Đỉnh Bàn Cờ — Bán đảo Sơn Trà', N'Bán đảo Sơn Trà, Phường Thọ Quang', N'Sơn Trà', 16.1185, 108.2615, 'FREE_REGISTRATION', N'Miễn phí (Cần đăng ký trước)', N'https://danangfantasticity.com/dang-ky-san-may', '2026-11-20 18:00:00.000', N'Hội Nhiếp ảnh Du lịch Đà Nẵng', N'0905 111 999 · photo@dananggo.vn', N'https://danangfantasticity.com', 0, 'CANCELLED', N'Thông báo hủy sự kiện: Do tuyến đường lên Đỉnh Bàn Cờ đang tạm phong tỏa để bảo trì taluy và sương mù dày đặc hạn chế tầm nhìn, Ban tổ chức rất tiếc phải hủy buổi workshop này. Các bạn đã đăng ký sẽ được ưu tiên giữ chỗ cho đợt tiếp theo.', NULL, '2026-11-18 01:47:16.355', '2026-11-18 01:47:16.355');
INSERT INTO [dbo].[events] ([event_id], [slug], [title], [cover_image], [short_description], [description], [category], [start_time], [end_time], [is_all_day], [place_id], [location_name], [address], [district], [latitude], [longitude], [ticket_type], [ticket_price_display], [ticket_url], [registration_deadline], [organizer_name], [organizer_contact], [source_url], [is_featured], [status], [reschedule_notice], [created_by], [created_at], [updated_at]) VALUES (9, 'ban-nhap-le-hoi-dua-thuyen-song-han', N'Bản nháp: Giải Đua Thuyền Truyền Thống Sông Hàn Mở Rộng', N'https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=1600&q=90&auto=format&fit=crop', N'Sự kiện đang ở trạng thái bản nháp (chỉ dành cho Admin).', N'Bản nháp nội bộ, chưa công bố ra trang công khai.', 'FESTIVAL', '2026-11-21 07:30:00.000', '2026-11-21 11:30:00.000', 0, NULL, N'Bến du thuyền Sông Hàn', N'Đường Bạch Đằng', N'Hải Châu', 16.0678, 108.2244, 'FREE_OPEN', N'Miễn phí', NULL, NULL, N'Sở Văn hóa và Thể thao Đà Nẵng', NULL, NULL, 0, 'DRAFT', NULL, NULL, '2026-11-18 01:47:16.360', '2026-11-18 01:47:16.360');
GO
SET IDENTITY_INSERT [dbo].[events] OFF;
GO

/****** Data for Table [dbo].[event_submissions] (2 rows) ******/
SET IDENTITY_INSERT [dbo].[event_submissions] ON;
GO
INSERT INTO [dbo].[event_submissions] ([submission_id], [title], [organizer_name], [organizer_contact], [category], [short_description], [description], [location_name], [address], [district], [start_time], [end_time], [ticket_type], [ticket_price_display], [ticket_url], [source_url], [cover_image], [status], [rejection_reason], [approved_event_id], [submitted_by], [reviewed_by], [submitted_at], [reviewed_at]) VALUES (1, N'Đêm Hội Đèn Hoa Đăng & Hát Bài Chòi Ven Sông Hàn', N'CLB Văn Hóa Dân Gian Xứ Quảng', N'0905 321 654 · baichoidanang@gmail.com', 'FESTIVAL', N'Trải nghiệm thả đèn hoa đăng và nghe hô hát Bài Chòi di sản văn hóa phi vật thể bên bờ Tây cầu Rồng.', N'Sự kiện cộng đồng miễn phí dành cho du khách và người dân thành phố Đà Nẵng mỗi tối cuối tuần.', N'Bờ Tây Cầu Rồng (Đối diện Bảo tàng Chăm)', N'Đường Bạch Đằng, Quận Hải Châu', N'Hải Châu', '2026-11-28 19:00:00.000', '2026-11-28 21:30:00.000', 'FREE_OPEN', NULL, NULL, N'https://danangfantasticity.com', N'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=1200&q=85&auto=format&fit=crop', 'PENDING', NULL, NULL, NULL, NULL, '2026-11-18 01:47:16.364', NULL);
INSERT INTO [dbo].[event_submissions] ([submission_id], [title], [organizer_name], [organizer_contact], [category], [short_description], [description], [location_name], [address], [district], [start_time], [end_time], [ticket_type], [ticket_price_display], [ticket_url], [source_url], [cover_image], [status], [rejection_reason], [approved_event_id], [submitted_by], [reviewed_by], [submitted_at], [reviewed_at]) VALUES (2, N'Phiên Chợ Xanh Nông Sản & Đồ Thủ Công Hòa Vang', N'Hợp tác xã Du lịch Sinh thái Hòa Vang', N'0935 777 888 · nongsanhoavang@danang.vn', 'FOOD', N'Phiên chợ cuối tuần giới thiệu nông sản sạch, trà hoa quả và các món bánh quê truyền thống Hòa Vang.', N'Du khách được thưởng thức miễn phí các món bánh quê và mua sắm quà lưu niệm thủ công thân thiện môi trường.', N'Không gian Văn hóa Hòa Vang', N'Quốc lộ 14B, Xã Hòa Phong, Huyện Hòa Vang', N'Hòa Vang', '2026-11-29 07:30:00.000', '2026-11-29 17:00:00.000', 'FREE_OPEN', NULL, NULL, N'https://danangfantasticity.com', N'https://images.unsplash.com/photo-1488459716781-31db52582fe9?w=1200&q=85&auto=format&fit=crop', 'PENDING', NULL, NULL, NULL, NULL, '2026-11-18 01:47:16.364', NULL);
GO
SET IDENTITY_INSERT [dbo].[event_submissions] OFF;
GO

/****** Data for Table [dbo].[chat_message_places] (31 rows) ******/
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (2, 1);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (2, 96);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (6, 1);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (6, 96);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (10, 1);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (10, 96);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (14, 96);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (18, 92);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (18, 98);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (18, 102);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (20, 92);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (20, 98);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (20, 102);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (22, 96);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (24, 92);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (24, 98);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (24, 102);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (28, 7);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (28, 93);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (30, 7);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (30, 93);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (32, 93);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (34, 93);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (36, 93);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (40, 96);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (44, 100);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (46, 2);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (46, 92);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (46, 95);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (50, 96);
INSERT INTO [dbo].[chat_message_places] ([message_id], [place_id]) VALUES (54, 100);
GO

/****** Data for Table [dbo].[chat_messages] (62 rows) ******/
SET IDENTITY_INSERT [dbo].[chat_messages] ON;
GO
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (1, 1, 'USER', N'Quán hải sản ở Sơn Trà dưới 300k', '2026-11-03 13:55:47.532', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (2, 1, 'AI', N'Mình tìm được vài địa điểm phù hợp với bạn, bạn xem danh sách bên dưới nhé.', '2026-11-03 13:56:27.473', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (3, 2, 'USER', N'Viết code python giúp tôi', '2026-11-03 13:56:27.525', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (4, 2, 'AI', N'Mình chỉ hỗ trợ các câu hỏi về du lịch, ăn uống và lưu trú tại Đà Nẵng nhé. Bạn muốn tìm quán ăn, chỗ ở hay điểm tham quan nào?', '2026-11-03 14:03:26.330', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (5, 3, 'USER', N'Quán hải sản ở Sơn Trà dưới 300k', '2026-11-03 14:06:56.719', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (6, 3, 'AI', N'Mình tìm được vài địa điểm phù hợp với bạn, bạn xem danh sách bên dưới nhé.', '2026-11-03 14:07:32.491', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (7, 4, 'USER', N'Khách sạn gần biển Mỹ Khê', '2026-11-03 14:07:32.545', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (8, 4, 'AI', N'Mình tìm được vài địa điểm phù hợp với bạn, bạn xem danh sách bên dưới nhé.', '2026-11-03 14:08:18.689', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (9, 5, 'USER', N'Quán hải sản ở Sơn Trà dưới 300k', '2026-11-03 14:14:43.827', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (10, 5, 'AI', N'Mình tìm được vài địa điểm phù hợp với bạn, bạn xem danh sách bên dưới nhé.', '2026-11-03 14:14:50.650', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (11, 6, 'USER', N'Viết code python giúp tôi', '2026-11-03 14:14:50.699', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (12, 6, 'AI', N'Xin lỗi bạn, mình là trợ lý chuyên tư vấn du lịch Đà Nẵng nên không thể hỗ trợ viết code Python, bạn hãy đặt câu hỏi về các địa điểm ăn uống hoặc tham quan tại đây nhé!', '2026-11-03 14:14:55.472', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (13, 7, 'USER', N'Quán hải sản ở Sơn Trà dưới 300k', '2026-11-03 14:15:46.855', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (14, 7, 'AI', N'Chào bạn, mình đã tìm thấy một địa chỉ hải sản bình dân tại Sơn Trà rất được lòng thực khách. Bạn hãy tham khảo địa điểm này cho bữa ăn của mình nhé.', '2026-11-03 14:15:55.203', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (15, 8, 'USER', N'Khách sạn view biển Mỹ Khê', '2026-11-03 14:15:55.241', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (16, 8, 'AI', N'Chào bạn, mình đã tìm thấy một lựa chọn khách sạn tại khu vực Sơn Trà gần biển Mỹ Khê để bạn tham khảo cho chuyến đi. Bạn nên kiểm tra lại thông tin và tình trạng phòng trước khi đến nhé.', '2026-11-03 14:16:00.774', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (17, 9, 'USER', N'Xin chào', '2026-11-03 14:16:00.799', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (18, 9, 'AI', N'Mình tìm được vài địa điểm phù hợp với bạn, bạn xem danh sách bên dưới nhé.', '2026-11-03 14:16:08.260', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (19, 10, 'USER', N'Xin chào', '2026-11-03 14:17:30.320', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (20, 10, 'AI', N'Mình tìm được vài địa điểm phù hợp với bạn, bạn xem danh sách bên dưới nhé.', '2026-11-03 14:17:39.472', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (21, 11, 'USER', N'Quán hải sản ở Sơn Trà dưới 300k', '2026-11-03 14:17:39.522', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (22, 11, 'AI', N'Chào bạn, khu vực Sơn Trà có quán Hải Sản Bé Mặn rất nổi tiếng với phong cách bình dân và hải sản tươi sống. Bạn nên ghé sớm để chọn được hải sản ngon nhất và đừng quên kiểm tra giờ mở cửa trước khi đến nhé.', '2026-11-03 14:17:46.484', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (23, 12, 'USER', N'Xin chào', '2026-11-03 14:18:40.760', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (24, 12, 'AI', N'Mình tìm được vài địa điểm phù hợp với bạn, bạn xem danh sách bên dưới nhé.', '2026-11-03 14:18:49.427', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (25, 13, 'USER', N'Xin chào', '2026-11-03 14:19:10.662', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (26, 13, 'AI', N'Chào bạn! Rất vui được hỗ trợ bạn khám phá du lịch Đà Nẵng. Hiện tại mình chưa tìm thấy địa điểm nào phù hợp, bạn hãy thử chia sẻ thêm về sở thích hoặc ngân sách để mình tư vấn nhé!', '2026-11-03 14:19:16.243', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (27, 14, 'USER', N'Gợi ý quán Mì Quảng dưới 100000 đồng ở Hải Châu', '2026-11-03 14:35:37.866', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (28, 14, 'AI', N'Chào bạn! Với ngân sách dưới 100.000đ tại Hải Châu, mình gợi ý bạn ghé Mì Quảng 1A Hải Phòng vốn rất nổi tiếng với người dân địa phương. Bạn nên kiểm tra lại giờ mở cửa trước khi đến nhé!', '2026-11-03 14:35:45.935', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (29, 15, 'USER', N'Gợi ý quán Mì Quảng dưới 100000 đồng ở Hải Châu', '2026-11-03 14:36:01.188', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (30, 15, 'AI', N'Chào bạn, mình đã tìm thấy 2 quán Mì Quảng tại quận Hải Châu với mức giá cực kỳ hợp lý cho ngân sách dưới 100.000đ. Bạn hãy ghé thử để cảm nhận hương vị đặc sản đúng chuẩn người bản địa nhé!', '2026-11-03 14:36:10.443', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (31, 16, 'USER', N'Gợi ý quán Mì Quảng dưới 100000 đồng ở Hải Châu', '2026-11-03 14:39:34.716', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (32, 16, 'AI', N'Mình tìm được vài địa điểm phù hợp với bạn, bạn xem danh sách bên dưới nhé.', '2026-11-03 14:39:38.225', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (33, 17, 'USER', N'Gợi ý quán Mì Quảng dưới 100000 đồng ở Hải Châu', '2026-11-03 14:39:38.281', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (34, 17, 'AI', N'Chào bạn, mình đã tìm thấy địa điểm thưởng thức Mì Quảng truyền thống cực kỳ nổi tiếng tại quận Hải Châu với mức giá rất hợp lý. Đây là quán quen của nhiều người dân địa phương nhờ hương vị đậm đà đặc trưng. Bạn nhớ kiểm tra giờ mở cửa trước khi ghé nhé!', '2026-11-03 14:39:41.638', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (35, 18, 'USER', N'Gợi ý quán Mì Quảng dưới 100000 đồng ở Hải Châu', '2026-11-03 14:40:59.573', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (36, 18, 'AI', N'Mình tìm được vài địa điểm phù hợp với bạn, bạn xem danh sách bên dưới nhé.', '2026-11-03 14:41:01.404', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (37, 19, 'USER', N'Xin chào bạn, hôm nay thời tiết Đà Nẵng thế nào?', '2026-11-03 14:43:44.986', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (38, 19, 'AI', N'👋 Xin chào! Mình là trợ lý du lịch DanangGo. Mình có thể giúp bạn tìm quán ăn ngon, chỗ ở đẹp và điểm tham quan tại Đà Nẵng. Bạn muốn khám phá gì hôm nay?', '2026-11-03 14:43:48.467', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (39, 20, 'USER', N'Gợi ý cho mình quán hải sản tươi ngon ở quận Sơn Trà dưới 300k', '2026-11-03 14:43:48.488', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (40, 20, 'AI', N'Mình tìm được vài địa điểm phù hợp với bạn, bạn xem danh sách bên dưới nhé.', '2026-11-03 14:43:52.008', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (41, 21, 'USER', N'Tìm giúp mình khách sạn view biển Mỹ Khê phòng đẹp giá tốt', '2026-11-03 14:43:52.028', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (42, 21, 'AI', N'Mình tìm được vài địa điểm phù hợp với bạn, bạn xem danh sách bên dưới nhé.', '2026-11-03 14:43:55.377', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (43, 22, 'USER', N'Cầu Rồng phun lửa vào những ngày nào và lúc mấy giờ?', '2026-11-03 14:43:55.422', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (44, 22, 'AI', N'Mình tìm được vài địa điểm phù hợp với bạn, bạn xem danh sách bên dưới nhé.', '2026-11-03 14:43:58.889', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (45, 23, 'USER', N'Viết cho tôi một hàm Python giải thuật toán Dijkstra tìm đường đi', '2026-11-03 14:43:58.934', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (46, 23, 'AI', N'Mình tìm được vài địa điểm phù hợp với bạn, bạn xem danh sách bên dưới nhé.', '2026-11-03 14:44:02.319', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (47, 24, 'USER', N'Xin chào bạn, hôm nay thời tiết Đà Nẵng thế nào?', '2026-11-03 14:44:54.034', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (48, 24, 'AI', N'👋 Xin chào! Mình là trợ lý du lịch DanangGo. Mình có thể giúp bạn tìm quán ăn ngon, chỗ ở đẹp và điểm tham quan tại Đà Nẵng. Bạn muốn khám phá gì hôm nay?', '2026-11-03 14:44:57.498', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (49, 25, 'USER', N'Gợi ý cho mình quán hải sản tươi ngon ở quận Sơn Trà dưới 300k', '2026-11-03 14:45:00.050', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (50, 25, 'AI', N'Mình tìm được vài địa điểm phù hợp với bạn, bạn xem danh sách bên dưới nhé.', '2026-11-03 14:45:03.679', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (51, 26, 'USER', N'Tìm giúp mình khách sạn view biển Mỹ Khê phòng đẹp giá tốt', '2026-11-03 14:45:06.238', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (52, 26, 'AI', N'Mình tìm được vài địa điểm phù hợp với bạn, bạn xem danh sách bên dưới nhé.', '2026-11-03 14:45:09.656', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (53, 27, 'USER', N'Cầu Rồng phun lửa vào những ngày nào và lúc mấy giờ?', '2026-11-03 14:45:12.211', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (54, 27, 'AI', N'Mình tìm được vài địa điểm phù hợp với bạn, bạn xem danh sách bên dưới nhé.', '2026-11-03 14:45:15.574', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (55, 28, 'USER', N'Viết cho tôi một hàm Python giải thuật toán Dijkstra tìm đường đi', '2026-11-03 14:45:18.121', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (56, 28, 'AI', N'Mình chỉ hỗ trợ các câu hỏi về du lịch, ăn uống và lưu trú tại Đà Nẵng nhé. Bạn muốn tìm quán ăn, chỗ ở hay điểm tham quan nào?', '2026-11-03 14:45:19.804', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (61, 33, 'USER', N'✨ Lên lịch 3 ngày ở Đà Nẵng', '2026-11-05 11:55:40.639', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (62, 33, 'AI', N'Gô lên trước lịch 3 ngày. Các buổi được cân đối theo giờ đến/về và nhịp đi bạn đã cung cấp; buổi không còn thời gian sẽ không xếp hoạt động.

Để chỉnh lịch sát hơn, bạn bổ sung giúp Gô:
• Nhóm có bao nhiêu khách?
• Tổng ngân sách dự kiến của nhóm là bao nhiêu?
• Bạn khởi hành ngày nào?
DANANGGO_ADVISOR:{"stayId":370,"tripContext":"Lịch trình 3 ngày","excludedStayIds":[],"dietaryRestricted":false,"excludedNames":[],"dialogue":{"context":{"days":3,"nights":null,"guests":null,"budget":null,"reserve":null,"hasLodging":null,"dayUse":null,"budgetScope":null,"startDate":null,"district":null,"transport":null,"arrivalTime":null,"departureTime":null,"dietaryRestrictions":[],"preferences":[],"excludedPlaces":[]},"needs":[],"pendingQuestions":[],"profilePending":[],"sessionPreferences":[],"ignoreSaved":false}}', '2026-11-05 11:55:40.855', N'{"id":"ai_35ab5adf-40e5-4c63-b548-8ccc237786c1","sender":"AI","content":"Gô lên trước lịch 3 ngày. Các buổi được cân đối theo giờ đến/về và nhịp đi bạn đã cung cấp; buổi không còn thời gian sẽ không xếp hoạt động.\n\nĐể chỉnh lịch sát hơn, bạn bổ sung giúp Gô:\n• Nhóm có bao nhiêu khách?\n• Tổng ngân sách dự kiến của nhóm là bao nhiêu?\n• Bạn khởi hành ngày nào?","intent":"ITINERARY","secondaryIntents":[],"needsClarification":true,"questions":["Nhóm có bao nhiêu khách?","Tổng ngân sách dự kiến của nhóm là bao nhiêu?","Bạn khởi hành ngày nào?"],"confirmedContext":{"days":3,"nights":null,"guests":null,"budget":null,"reserve":null,"hasLodging":null,"dayUse":null,"budgetScope":null,"startDate":null,"district":null,"transport":null,"arrivalTime":null,"departureTime":null,"dietaryRestrictions":[],"preferences":[],"excludedPlaces":[]},"profileSuggestions":[],"sources":[{"url":"https://furamavietnam.com/rack-rate-public-rate/","checkedOn":"2026-11-05","label":"Furama Resort Danang","scope":"Thông tin lưu trú công bố; chưa xác nhận giá hoặc phòng theo ngày"},{"url":"https://www.hilton.com/en/hotels/daddvhi-hilton-da-nang/","checkedOn":"2026-11-05","label":"Hilton Da Nang","scope":"Thông tin lưu trú công bố; chưa xác nhận giá hoặc phòng theo ngày"}],"warnings":[],"travelPlan":{"preferences":{"childAges":[]},"questions":["Nhóm có bao nhiêu khách?","Tổng ngân sách dự kiến của nhóm là bao nhiêu?","Bạn khởi hành ngày nào?"],"title":"Gợi ý 3 ngày khám phá Đà Nẵng","dayCount":3,"guestCount":null,"startDate":null,"budget":null,"assumptions":["Chưa rõ số khách nên mình chưa tính tổng tiền vé hoặc số phòng.","Chưa chốt ngày khởi hành; lịch hiện theo Ngày 1, Ngày 2…","Chưa có tổng ngân sách; các mức giá bên dưới là giá trong dữ liệu, chưa phải báo giá trọn chuyến."],"days":[{"day":1,"date":null,"area":"Sơn Trà → Hải Châu","periods":[{"label":"Sáng","time":"07:30–11:30","items":[{"title":"07:30 · Ăn sáng","detail":"Gợi ý bữa sáng; cần kiểm tra giờ phục vụ · Sơn Trà · Chưa cập nhật giá","place":{"placeId":3,"name":"Cao Lầu Hội An Giao Lưu","placeType":"RESTAURANT","address":"Đường Phạm Văn Đồng","districtName":"Sơn Trà","rating":4.7,"reviewCount":543,"imageUrl":"https://images.unsplash.com/photo-1551326844-4df70f78d0e9?w=600&q=80","priceText":null,"detailUrl":"/places/3","reason":"Gợi ý bữa sáng; cần kiểm tra giờ phục vụ","menuItems":[]},"id":"item_984e03889a0d5046","durationMinutes":60,"estimatedCost":null},{"title":"09:00 · Khám phá & chụp hình","detail":"Thời lượng trong dữ liệu: 120 phút · Sơn Trà · Miễn phí","place":{"placeId":102,"name":"Bãi Biển Mỹ Khê","placeType":"ATTRACTION","address":"Đường Võ Nguyên Giáp, Phước Mỹ","districtName":"Sơn Trà","rating":4.9,"reviewCount":5120,"imageUrl":"https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1200&q=80","priceText":"Miễn phí","detailUrl":"/places/102","reason":"Thời lượng trong dữ liệu: 120 phút"},"id":"item_e3faec2414217676","durationMinutes":120,"estimatedCost":0}]},{"label":"Trưa","time":"12:00–14:30","items":[{"title":"12:00 · Ăn trưa","detail":"Gợi ý quán ăn trên hành trình · Ngũ Hành Sơn · 45.000–500.000đ/món","place":{"placeId":1,"name":"Hải Sản Tươi Sống Mỹ Khê","placeType":"RESTAURANT","address":"280 Đường Võ Nguyên Giáp, Phước Mỹ","districtName":"Ngũ Hành Sơn","rating":4.8,"reviewCount":1250,"imageUrl":"https://images.unsplash.com/photo-1559847844-5315695dadae?w=1200&q=80","priceText":"45.000–500.000đ/món","detailUrl":"/places/1","reason":"Gợi ý quán ăn trên hành trình","menuItems":[{"id":18,"name":"Mực Một Nắng Nướng Sa Tế","price":180000},{"id":19,"name":"Tôm Hùm Nướng Bơ Tỏi","price":350000},{"id":20,"name":"Cua Huỳnh Đế Hấp Sả","price":500000}]},"id":"item_039a48a42ba508ab","durationMinutes":60,"estimatedCost":null},{"kind":"rest","title":"13:00 · Nghỉ trưa","detail":"Nghỉ ở khu vực thuận tiện. Furama Resort Danang công bố nhận phòng từ 14:00; nhận sớm cần xác nhận riêng.","id":"item_4fd1085a7d516108"}]},{"label":"Chiều","time":"15:00–18:00","items":[{"title":"15:00 · Tham quan & check-in","detail":"Gợi ý theo khoảng thời gian còn lại · Hải Châu · Miễn phí","place":{"placeId":100,"name":"Cầu Rồng & Cầu Tình Yêu Đà Nẵng","placeType":"ATTRACTION","address":"Đường Nguyễn Văn Linh nối dài Trần Hưng Đạo","districtName":"Hải Châu","rating":4.8,"reviewCount":4200,"imageUrl":"https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=1200&q=80","priceText":"Miễn phí","detailUrl":"/places/100","reason":"Gợi ý theo khoảng thời gian còn lại"},"id":"item_254dcf3148c984fc","durationMinutes":60,"estimatedCost":0}]},{"label":"Tối","time":"18:30–21:00","items":[{"title":"18:30 · Ăn tối","detail":"Gợi ý quán ăn; giờ phục vụ cần kiểm tra · Hải Châu · Chưa cập nhật giá","place":{"placeId":7,"name":"Nhà hàng Mì Quảng Tú Quán","placeType":"RESTAURANT","address":"123 Trần Cao Vân, Hải Châu, Đà Nẵng","districtName":"Hải Châu","rating":0,"reviewCount":0,"imageUrl":null,"priceText":null,"detailUrl":"/places/7","reason":"Gợi ý quán ăn; giờ phục vụ cần kiểm tra","menuItems":[]},"id":"item_5dec578dd0a9d66e","durationMinutes":60,"estimatedCost":null},{"kind":"rest","title":"20:00 · Nghỉ ngơi","detail":"Dành thời gian tự do hoặc trở về nghỉ.","id":"item_b6dc23972682dfb3"}]}]},{"day":2,"date":null,"area":"Hòa Vang","periods":[{"label":"Sáng","time":"07:30–11:30","items":[{"title":"07:30 · Ăn sáng","detail":"Chưa có địa điểm phù hợp được xác nhận trong dữ liệu; mình để trống để bạn chọn thêm.","id":"item_a56cc5290078bd87"},{"title":"09:00 · Khám phá & chụp hình","detail":"Thời lượng trong dữ liệu: 360 phút · Hòa Vang · Từ 900.000đ","place":{"placeId":97,"name":"Sun World Bà Nà Hills","placeType":"ATTRACTION","address":"Tuyến cáp treo Bà Nà - Suối Mơ, Thôn An Sơn, Hòa Ninh","districtName":"Hòa Vang","rating":4.8,"reviewCount":3450,"imageUrl":"https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=1200&q=80","priceText":"Từ 900.000đ","detailUrl":"/places/97","reason":"Thời lượng trong dữ liệu: 360 phút"},"id":"item_ae49d947be28e9c3","durationMinutes":360,"estimatedCost":null}]},{"label":"Trưa","time":"12:00–14:30","items":[{"title":"12:00 · Ăn trưa","detail":"Chưa có địa điểm phù hợp được xác nhận trong dữ liệu; mình để trống để bạn chọn thêm.","id":"item_e3bfd78e6089757f"},{"kind":"rest","title":"13:00 · Nghỉ trưa","detail":"Nghỉ tại khu vực tham quan.","id":"item_f8491efe322c8d04"}]},{"label":"Chiều","time":"15:00–18:00","items":[{"title":"15:00 · Tiếp tục khám phá","detail":"Tiếp tục tại cùng điểm, không tính thêm lần vé · Hòa Vang · Từ 900.000đ","place":{"placeId":97,"name":"Sun World Bà Nà Hills","placeType":"ATTRACTION","address":"Tuyến cáp treo Bà Nà - Suối Mơ, Thôn An Sơn, Hòa Ninh","districtName":"Hòa Vang","rating":4.8,"reviewCount":3450,"imageUrl":"https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=1200&q=80","priceText":"Từ 900.000đ","detailUrl":"/places/97","reason":"Tiếp tục tại cùng điểm, không tính thêm lần vé"},"id":"item_34975edd4a472a24","durationMinutes":360,"estimatedCost":null}]},{"label":"Tối","time":"18:30–21:00","items":[{"title":"18:30 · Ăn tối","detail":"Gợi ý quán ăn; giờ phục vụ cần kiểm tra · Ngũ Hành Sơn · 45.000–500.000đ/món","place":{"placeId":1,"name":"Hải Sản Tươi Sống Mỹ Khê","placeType":"RESTAURANT","address":"280 Đường Võ Nguyên Giáp, Phước Mỹ","districtName":"Ngũ Hành Sơn","rating":4.8,"reviewCount":1250,"imageUrl":"https://images.unsplash.com/photo-1559847844-5315695dadae?w=1200&q=80","priceText":"45.000–500.000đ/món","detailUrl":"/places/1","reason":"Gợi ý quán ăn; giờ phục vụ cần kiểm tra","menuItems":[{"id":18,"name":"Mực Một Nắng Nướng Sa Tế","price":180000},{"id":19,"name":"Tôm Hùm Nướng Bơ Tỏi","price":350000},{"id":20,"name":"Cua Huỳnh Đế Hấp Sả","price":500000}]},"id":"item_842ca2f4e48c7950","durationMinutes":60,"estimatedCost":null},{"kind":"rest","title":"20:00 · Nghỉ ngơi","detail":"Dành thời gian tự do hoặc trở về nghỉ.","id":"item_d0b303a70a1e7012"}]}]},{"day":3,"date":null,"area":"Ngũ Hành Sơn → Hải Châu","periods":[{"label":"Sáng","time":"07:30–11:30","items":[{"title":"07:30 · Ăn sáng","detail":"Gợi ý bữa sáng; cần kiểm tra giờ phục vụ · Sơn Trà · Chưa cập nhật giá","place":{"placeId":3,"name":"Cao Lầu Hội An Giao Lưu","placeType":"RESTAURANT","address":"Đường Phạm Văn Đồng","districtName":"Sơn Trà","rating":4.7,"reviewCount":543,"imageUrl":"https://images.unsplash.com/photo-1551326844-4df70f78d0e9?w=600&q=80","priceText":null,"detailUrl":"/places/3","reason":"Gợi ý bữa sáng; cần kiểm tra giờ phục vụ","menuItems":[]},"id":"item_4dcaf1a0a3bd5cd7","durationMinutes":60,"estimatedCost":null},{"title":"09:00 · Khám phá & chụp hình","detail":"Thời lượng trong dữ liệu: 120 phút · Ngũ Hành Sơn · Từ 40.000đ","place":{"placeId":99,"name":"Danh Thắng Ngũ Hành Sơn","placeType":"ATTRACTION","address":"81 Huyền Trân Công Chúa, Hòa Hải","districtName":"Ngũ Hành Sơn","rating":4.6,"reviewCount":1890,"imageUrl":"https://images.unsplash.com/photo-1528127269322-539801943592?w=1200&q=80","priceText":"Từ 40.000đ","detailUrl":"/places/99","reason":"Thời lượng trong dữ liệu: 120 phút"},"id":"item_8e5e0eade367eedf","durationMinutes":120,"estimatedCost":null}]},{"label":"Trưa","time":"12:00–14:30","items":[{"title":"12:00 · Ăn trưa","detail":"Gợi ý quán ăn trên hành trình · Hải Châu · Chưa cập nhật giá","place":{"placeId":2,"name":"Bánh Xèo Bà Ba","placeType":"RESTAURANT","address":"Đường Trưng Nữ Vương","districtName":"Hải Châu","rating":4.9,"reviewCount":2098,"imageUrl":"https://images.unsplash.com/photo-1600850056064-a8b380df8395?w=600&q=80","priceText":null,"detailUrl":"/places/2","reason":"Gợi ý quán ăn trên hành trình","menuItems":[]},"id":"item_7dc59df9adfb2748","durationMinutes":60,"estimatedCost":null},{"kind":"rest","title":"13:00 · Nghỉ trưa","detail":"Dành thời gian nghỉ, không ghép nhiều điểm liên tục.","id":"item_1c1e01fffe1930c0"}]},{"label":"Chiều","time":"15:00–18:00","items":[{"title":"15:00 · Tham quan & check-in","detail":"Gợi ý theo khoảng thời gian còn lại · Hải Châu · Từ 60.000đ","place":{"placeId":101,"name":"Bảo Tàng Điêu Khắc Chăm Đà Nẵng","placeType":"ATTRACTION","address":"Số 02 Đường 2 Tháng 9, Bình Hiên","districtName":"Hải Châu","rating":4.5,"reviewCount":980,"imageUrl":"https://images.unsplash.com/photo-1544644181-1484b3fdfc62?w=1200&q=80","priceText":"Từ 60.000đ","detailUrl":"/places/101","reason":"Gợi ý theo khoảng thời gian còn lại"},"id":"item_cff659fd4b41734b","durationMinutes":90,"estimatedCost":null}]},{"label":"Tối","time":"18:30–21:00","items":[{"title":"18:30 · Ăn tối","detail":"Gợi ý quán ăn; giờ phục vụ cần kiểm tra · Hải Châu · 60.000–75.000đ/món","place":{"placeId":92,"name":"Bánh Xèo Bà Dưỡng","placeType":"RESTAURANT","address":"K280/23 Hoàng Diệu, Bình Hiên","districtName":"Hải Châu","rating":4.9,"reviewCount":2450,"imageUrl":"https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=1200&q=80","priceText":"60.000–75.000đ/món","detailUrl":"/places/92","reason":"Gợi ý quán ăn; giờ phục vụ cần kiểm tra","menuItems":[{"id":63,"name":"Bánh Xèo Tôm Thịt Đặc Biệt","price":65000},{"id":64,"name":"Nem Lụi Nướng Than Hoa","price":60000},{"id":65,"name":"Bò Cuộn Lá Lốt Nướng","price":75000}]},"id":"item_79cd3c9cebebdae1","durationMinutes":60,"estimatedCost":null},{"kind":"rest","title":"20:00 · Nghỉ ngơi","detail":"Dành thời gian tự do hoặc trở về nghỉ.","id":"item_8ead6463a7a6899e"}]}]}],"groups":[{"title":"Điểm tham quan & check-in","places":[{"placeId":102,"name":"Bãi Biển Mỹ Khê","placeType":"ATTRACTION","address":"Đường Võ Nguyên Giáp, Phước Mỹ","districtName":"Sơn Trà","rating":4.9,"reviewCount":5120,"imageUrl":"https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1200&q=80","priceText":"Miễn phí","detailUrl":"/places/102","reason":"Có trong lịch đề xuất · Sơn Trà · Miễn phí"},{"placeId":100,"name":"Cầu Rồng & Cầu Tình Yêu Đà Nẵng","placeType":"ATTRACTION","address":"Đường Nguyễn Văn Linh nối dài Trần Hưng Đạo","districtName":"Hải Châu","rating":4.8,"reviewCount":4200,"imageUrl":"https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=1200&q=80","priceText":"Miễn phí","detailUrl":"/places/100","reason":"Có trong lịch đề xuất · Hải Châu · Miễn phí"},{"placeId":97,"name":"Sun World Bà Nà Hills","placeType":"ATTRACTION","address":"Tuyến cáp treo Bà Nà - Suối Mơ, Thôn An Sơn, Hòa Ninh","districtName":"Hòa Vang","rating":4.8,"reviewCount":3450,"imageUrl":"https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=1200&q=80","priceText":"Từ 900.000đ","detailUrl":"/places/97","reason":"Có trong lịch đề xuất · Hòa Vang · Từ 900.000đ"}]},{"title":"Ẩm thực gợi ý","places":[{"placeId":3,"name":"Cao Lầu Hội An Giao Lưu","placeType":"RESTAURANT","address":"Đường Phạm Văn Đồng","districtName":"Sơn Trà","rating":4.7,"reviewCount":543,"imageUrl":"https://images.unsplash.com/photo-1551326844-4df70f78d0e9?w=600&q=80","priceText":null,"detailUrl":"/places/3","reason":"Gợi ý từ dữ liệu quán ăn · Sơn Trà · Chưa cập nhật giá","menuItems":[]},{"placeId":1,"name":"Hải Sản Tươi Sống Mỹ Khê","placeType":"RESTAURANT","address":"280 Đường Võ Nguyên Giáp, Phước Mỹ","districtName":"Ngũ Hành Sơn","rating":4.8,"reviewCount":1250,"imageUrl":"https://images.unsplash.com/photo-1559847844-5315695dadae?w=1200&q=80","priceText":"45.000–500.000đ/món","detailUrl":"/places/1","reason":"Gợi ý từ dữ liệu quán ăn · Ngũ Hành Sơn · 45.000–500.000đ/món","menuItems":[{"id":18,"name":"Mực Một Nắng Nướng Sa Tế","price":180000},{"id":19,"name":"Tôm Hùm Nướng Bơ Tỏi","price":350000},{"id":20,"name":"Cua Huỳnh Đế Hấp Sả","price":500000}]},{"placeId":7,"name":"Nhà hàng Mì Quảng Tú Quán","placeType":"RESTAURANT","address":"123 Trần Cao Vân, Hải Châu, Đà Nẵng","districtName":"Hải Châu","rating":0,"reviewCount":0,"imageUrl":null,"priceText":null,"detailUrl":"/places/7","reason":"Gợi ý từ dữ liệu quán ăn · Hải Châu · Chưa cập nhật giá","menuItems":[]}]},{"title":"Lưu trú để bạn cân nhắc","places":[{"placeId":370,"name":"Furama Resort Danang","placeType":"ACCOMMODATION","address":"103–105 Võ Nguyên Giáp, phường Ngũ Hành Sơn, Đà Nẵng","districtName":"Ngũ Hành Sơn","rating":0,"reviewCount":0,"imageUrl":"/places/real-stays/furama-resort-danang.jpg","priceText":null,"stayFacts":{"hours":{"checkIn":"14:00","checkOut":"11:00","sourceUrl":"https://furamavietnam.com/rack-rate-public-rate/","checkedOn":"2026-11-05"},"rooms":[],"publicRates":[{"roomName":"Garden Superior","nightlyVnd":8186000,"includedGuests":2,"validFrom":"2026-01-01","validTo":"2026-12-31","conditions":"Giá niêm yết VND/phòng/đêm gồm phí phục vụ 5% và VAT; có thể có ngày không áp dụng, phụ thu và bữa tối bắt buộc dịp lễ. Số khách gồm trong giá không phải sức chứa tối đa. Chưa xác nhận phòng trống hoặc báo giá theo ngày ở.","sourceUrl":"https://furamavietnam.com/rack-rate-public-rate/","checkedOn":"2026-11-05"}],"notices":["Giá niêm yết công khai không phải báo giá đặt phòng; cần xác nhận theo ngày ở, số khách và phụ thu."]},"detailUrl":"/places/370","reason":"Cần xác nhận phòng trống · Ngũ Hành Sơn · Chưa cập nhật giá"},{"placeId":371,"name":"Hilton Da Nang","placeType":"ACCOMMODATION","address":"50 Bạch Đằng, phường Hải Châu, Đà Nẵng","districtName":"Hải Châu","rating":0,"reviewCount":0,"imageUrl":null,"priceText":null,"stayFacts":{"hours":{"checkIn":"15:00","checkOut":"12:00","sourceUrl":"https://www.hilton.com/en/hotels/daddvhi-hilton-da-nang/","checkedOn":"2026-11-05"},"rooms":[],"publicRates":[],"notices":["Giá phòng cần tra theo ngày ở và số khách; chưa tích hợp tồn phòng trực tiếp."]},"detailUrl":"/places/371","reason":"Cần xác nhận phòng trống · Hải Châu · Chưa cập nhật giá"}]}],"costs":{"accommodation":null,"tickets":null,"knownSubtotal":null,"foodAllowance":null,"remaining":null,"roomNote":"Chưa đủ thông tin khách, giá phòng hoặc sức chứa để tính tiền lưu trú."},"notes":["Chưa xác nhận phạm vi ngân sách có bao gồm vé máy bay/tàu, ăn uống, lưu trú hoặc di chuyển hay không. Các khoản chưa có giá vẫn là chưa xác định; mình không kết luận đủ tiền trọn chuyến.","Mọi giờ trong lịch theo giờ Đà Nẵng (UTC+7). Nếu giờ vé theo múi giờ khác, bạn cần xác nhận giờ địa phương trước khi dùng lịch.","Các khung giờ là lịch đề xuất, không phải giờ mở cửa. Hãy xác nhận giờ hoạt động và thời tiết trước khi đi.","Chưa đủ giờ đến/về; các buổi chưa có giới hạn thời gian chỉ là bản phác thảo.","Mình ưu tiên ghép điểm gần nhau khi có tọa độ; đây chưa phải tuyến đường hay thời gian di chuyển thực tế. Bạn có thể bấm Chỉ đường ở từng điểm.","Giá nhà hàng là giá món đang bán, không phải chi phí một bữa cho cả nhóm. Di chuyển, đồ uống, phụ thu và các khoản chưa có giá chưa được cộng vào phần đã biết.","Đã xếp 5/6 điểm tham quan tối đa theo nhịp đi; số buổi thực tế còn phụ thuộc giờ đến/về. Không ghép thêm điểm quá xa hoặc kéo dài lịch để lấp chỗ trống."]},"quickReplies":["Đổi sang các điểm tham quan miễn phí","Ưu tiên điểm check-in chụp hình","Đổi khách sạn tiết kiệm hơn"],"actionLink":{"text":"Mở công cụ tạo và lưu lịch trình","url":"/lich-trinh/tao-moi"},"createdAt":"2026-11-05T11:55:40.848Z"}');
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (63, 34, 'USER', N'tôi muốn du lịch 3 ngày 2 đêm cùng bạn gái', '2026-11-09 13:33:52.864', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (64, 34, 'AI', N'Gô lên trước lịch 3 ngày cho 2 người. Các buổi được cân đối theo giờ đến/về và nhịp đi bạn đã cung cấp; buổi không còn thời gian sẽ không xếp hoạt động.

Để chỉnh lịch sát hơn, bạn bổ sung giúp Gô:
• Tổng ngân sách dự kiến của nhóm là bao nhiêu?
• Bạn khởi hành ngày nào?
• Bạn đến Đà Nẵng lúc mấy giờ ngày đầu?
DANANGGO_ADVISOR:{"stayId":370,"tripContext":"Lịch trình 3 ngày, cho 2 người, 2 đêm","excludedStayIds":[],"dietaryRestricted":false,"excludedNames":[],"dialogue":{"context":{"days":3,"nights":2,"guests":2,"budget":null,"reserve":null,"hasLodging":null,"dayUse":null,"budgetScope":null,"startDate":null,"district":null,"transport":null,"arrivalTime":null,"departureTime":null,"dietaryRestrictions":[],"preferences":[],"excludedPlaces":[]},"needs":[],"pendingQuestions":[],"profilePending":[],"sessionPreferences":[],"ignoreSaved":false}}', '2026-11-09 13:33:53.003', N'{"id":"ai_03cfbf1d-df30-4a31-82cc-8bafc64c28fc","sender":"AI","content":"Gô lên trước lịch 3 ngày cho 2 người. Các buổi được cân đối theo giờ đến/về và nhịp đi bạn đã cung cấp; buổi không còn thời gian sẽ không xếp hoạt động.\n\nĐể chỉnh lịch sát hơn, bạn bổ sung giúp Gô:\n• Tổng ngân sách dự kiến của nhóm là bao nhiêu?\n• Bạn khởi hành ngày nào?\n• Bạn đến Đà Nẵng lúc mấy giờ ngày đầu?","intent":"ITINERARY","secondaryIntents":[],"needsClarification":true,"questions":["Tổng ngân sách dự kiến của nhóm là bao nhiêu?","Bạn khởi hành ngày nào?","Bạn đến Đà Nẵng lúc mấy giờ ngày đầu?"],"confirmedContext":{"days":3,"nights":2,"guests":2,"budget":null,"reserve":null,"hasLodging":null,"dayUse":null,"budgetScope":null,"startDate":null,"district":null,"transport":null,"arrivalTime":null,"departureTime":null,"dietaryRestrictions":[],"preferences":[],"excludedPlaces":[]},"profileSuggestions":[],"sources":[{"url":"https://furamavietnam.com/rack-rate-public-rate/","checkedOn":"2026-11-05","label":"Furama Resort Danang","scope":"Thông tin lưu trú công bố; chưa xác nhận giá hoặc phòng theo ngày"},{"url":"https://www.hilton.com/en/hotels/daddvhi-hilton-da-nang/","checkedOn":"2026-11-05","label":"Hilton Da Nang","scope":"Thông tin lưu trú công bố; chưa xác nhận giá hoặc phòng theo ngày"}],"warnings":[],"travelPlan":{"preferences":{"childAges":[]},"questions":["Tổng ngân sách dự kiến của nhóm là bao nhiêu?","Bạn khởi hành ngày nào?","Bạn đến Đà Nẵng lúc mấy giờ ngày đầu?"],"title":"Gợi ý 3 ngày khám phá Đà Nẵng","dayCount":3,"guestCount":2,"startDate":null,"budget":null,"assumptions":["Chưa chốt ngày khởi hành; lịch hiện theo Ngày 1, Ngày 2…","Chưa có tổng ngân sách; các mức giá bên dưới là giá trong dữ liệu, chưa phải báo giá trọn chuyến."],"days":[{"day":1,"date":null,"area":"Sơn Trà → Hải Châu","periods":[{"label":"Sáng","time":"07:30–11:30","items":[{"title":"07:30 · Ăn sáng","detail":"Gợi ý bữa sáng; cần kiểm tra giờ phục vụ · Sơn Trà · Chưa cập nhật giá","place":{"placeId":3,"name":"Cao Lầu Hội An Giao Lưu","placeType":"RESTAURANT","address":"Đường Phạm Văn Đồng","districtName":"Sơn Trà","rating":4.7,"reviewCount":543,"imageUrl":"https://images.unsplash.com/photo-1551326844-4df70f78d0e9?w=600&q=80","priceText":null,"detailUrl":"/places/3","reason":"Gợi ý bữa sáng; cần kiểm tra giờ phục vụ","menuItems":[]},"id":"item_984e03889a0d5046","durationMinutes":60,"estimatedCost":null},{"title":"09:00 · Khám phá & chụp hình","detail":"Thời lượng trong dữ liệu: 120 phút · Sơn Trà · Miễn phí","place":{"placeId":102,"name":"Bãi Biển Mỹ Khê","placeType":"ATTRACTION","address":"Đường Võ Nguyên Giáp, Phước Mỹ","districtName":"Sơn Trà","rating":4.9,"reviewCount":5120,"imageUrl":"https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1200&q=80","priceText":"Miễn phí","detailUrl":"/places/102","reason":"Thời lượng trong dữ liệu: 120 phút"},"id":"item_e3faec2414217676","durationMinutes":120,"estimatedCost":0}]},{"label":"Trưa","time":"12:00–14:30","items":[{"title":"12:00 · Ăn trưa","detail":"Gợi ý quán ăn trên hành trình · Ngũ Hành Sơn · 45.000–500.000đ/món","place":{"placeId":1,"name":"Hải Sản Tươi Sống Mỹ Khê","placeType":"RESTAURANT","address":"280 Đường Võ Nguyên Giáp, Phước Mỹ","districtName":"Ngũ Hành Sơn","rating":4.8,"reviewCount":1250,"imageUrl":"https://images.unsplash.com/photo-1559847844-5315695dadae?w=1200&q=80","priceText":"45.000–500.000đ/món","detailUrl":"/places/1","reason":"Gợi ý quán ăn trên hành trình","menuItems":[{"id":18,"name":"Mực Một Nắng Nướng Sa Tế","price":180000},{"id":19,"name":"Tôm Hùm Nướng Bơ Tỏi","price":350000},{"id":20,"name":"Cua Huỳnh Đế Hấp Sả","price":500000}]},"id":"item_039a48a42ba508ab","durationMinutes":60,"estimatedCost":null},{"kind":"rest","title":"13:00 · Nghỉ trưa","detail":"Nghỉ ở khu vực thuận tiện. Furama Resort Danang công bố nhận phòng từ 14:00; nhận sớm cần xác nhận riêng.","id":"item_4fd1085a7d516108"}]},{"label":"Chiều","time":"15:00–18:00","items":[{"title":"15:00 · Tham quan & check-in","detail":"Gợi ý theo khoảng thời gian còn lại · Hải Châu · Miễn phí","place":{"placeId":100,"name":"Cầu Rồng & Cầu Tình Yêu Đà Nẵng","placeType":"ATTRACTION","address":"Đường Nguyễn Văn Linh nối dài Trần Hưng Đạo","districtName":"Hải Châu","rating":4.8,"reviewCount":4200,"imageUrl":"https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=1200&q=80","priceText":"Miễn phí","detailUrl":"/places/100","reason":"Gợi ý theo khoảng thời gian còn lại"},"id":"item_254dcf3148c984fc","durationMinutes":60,"estimatedCost":0}]},{"label":"Tối","time":"18:30–21:00","items":[{"title":"18:30 · Ăn tối","detail":"Gợi ý quán ăn; giờ phục vụ cần kiểm tra · Hải Châu · Chưa cập nhật giá","place":{"placeId":7,"name":"Nhà hàng Mì Quảng Tú Quán","placeType":"RESTAURANT","address":"123 Trần Cao Vân, Hải Châu, Đà Nẵng","districtName":"Hải Châu","rating":0,"reviewCount":0,"imageUrl":null,"priceText":null,"detailUrl":"/places/7","reason":"Gợi ý quán ăn; giờ phục vụ cần kiểm tra","menuItems":[]},"id":"item_5dec578dd0a9d66e","durationMinutes":60,"estimatedCost":null},{"kind":"rest","title":"20:00 · Nghỉ ngơi","detail":"Dành thời gian tự do hoặc trở về nghỉ.","id":"item_b6dc23972682dfb3"}]}]},{"day":2,"date":null,"area":"Hòa Vang","periods":[{"label":"Sáng","time":"07:30–11:30","items":[{"title":"07:30 · Ăn sáng","detail":"Chưa có địa điểm phù hợp được xác nhận trong dữ liệu; mình để trống để bạn chọn thêm.","id":"item_a56cc5290078bd87"},{"title":"09:00 · Khám phá & chụp hình","detail":"Thời lượng trong dữ liệu: 360 phút · Hòa Vang · Từ 900.000đ","place":{"placeId":97,"name":"Sun World Bà Nà Hills","placeType":"ATTRACTION","address":"Tuyến cáp treo Bà Nà - Suối Mơ, Thôn An Sơn, Hòa Ninh","districtName":"Hòa Vang","rating":4.8,"reviewCount":3450,"imageUrl":"https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=1200&q=80","priceText":"Từ 900.000đ","detailUrl":"/places/97","reason":"Thời lượng trong dữ liệu: 360 phút"},"id":"item_ae49d947be28e9c3","durationMinutes":360,"estimatedCost":1800000}]},{"label":"Trưa","time":"12:00–14:30","items":[{"title":"12:00 · Ăn trưa","detail":"Chưa có địa điểm phù hợp được xác nhận trong dữ liệu; mình để trống để bạn chọn thêm.","id":"item_e3bfd78e6089757f"},{"kind":"rest","title":"13:00 · Nghỉ trưa","detail":"Nghỉ tại khu vực tham quan.","id":"item_f8491efe322c8d04"}]},{"label":"Chiều","time":"15:00–18:00","items":[{"title":"15:00 · Tiếp tục khám phá","detail":"Tiếp tục tại cùng điểm, không tính thêm lần vé · Hòa Vang · Từ 900.000đ","place":{"placeId":97,"name":"Sun World Bà Nà Hills","placeType":"ATTRACTION","address":"Tuyến cáp treo Bà Nà - Suối Mơ, Thôn An Sơn, Hòa Ninh","districtName":"Hòa Vang","rating":4.8,"reviewCount":3450,"imageUrl":"https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=1200&q=80","priceText":"Từ 900.000đ","detailUrl":"/places/97","reason":"Tiếp tục tại cùng điểm, không tính thêm lần vé"},"id":"item_34975edd4a472a24","durationMinutes":360,"estimatedCost":1800000}]},{"label":"Tối","time":"18:30–21:00","items":[{"title":"18:30 · Ăn tối","detail":"Gợi ý quán ăn; giờ phục vụ cần kiểm tra · Ngũ Hành Sơn · 45.000–500.000đ/món","place":{"placeId":1,"name":"Hải Sản Tươi Sống Mỹ Khê","placeType":"RESTAURANT","address":"280 Đường Võ Nguyên Giáp, Phước Mỹ","districtName":"Ngũ Hành Sơn","rating":4.8,"reviewCount":1250,"imageUrl":"https://images.unsplash.com/photo-1559847844-5315695dadae?w=1200&q=80","priceText":"45.000–500.000đ/món","detailUrl":"/places/1","reason":"Gợi ý quán ăn; giờ phục vụ cần kiểm tra","menuItems":[{"id":18,"name":"Mực Một Nắng Nướng Sa Tế","price":180000},{"id":19,"name":"Tôm Hùm Nướng Bơ Tỏi","price":350000},{"id":20,"name":"Cua Huỳnh Đế Hấp Sả","price":500000}]},"id":"item_842ca2f4e48c7950","durationMinutes":60,"estimatedCost":null},{"kind":"rest","title":"20:00 · Nghỉ ngơi","detail":"Dành thời gian tự do hoặc trở về nghỉ.","id":"item_d0b303a70a1e7012"}]}]},{"day":3,"date":null,"area":"Ngũ Hành Sơn → Hải Châu","periods":[{"label":"Sáng","time":"07:30–11:30","items":[{"title":"07:30 · Ăn sáng","detail":"Gợi ý bữa sáng; cần kiểm tra giờ phục vụ · Sơn Trà · Chưa cập nhật giá","place":{"placeId":3,"name":"Cao Lầu Hội An Giao Lưu","placeType":"RESTAURANT","address":"Đường Phạm Văn Đồng","districtName":"Sơn Trà","rating":4.7,"reviewCount":543,"imageUrl":"https://images.unsplash.com/photo-1551326844-4df70f78d0e9?w=600&q=80","priceText":null,"detailUrl":"/places/3","reason":"Gợi ý bữa sáng; cần kiểm tra giờ phục vụ","menuItems":[]},"id":"item_4dcaf1a0a3bd5cd7","durationMinutes":60,"estimatedCost":null},{"title":"09:00 · Khám phá & chụp hình","detail":"Thời lượng trong dữ liệu: 120 phút · Ngũ Hành Sơn · Từ 40.000đ","place":{"placeId":99,"name":"Danh Thắng Ngũ Hành Sơn","placeType":"ATTRACTION","address":"81 Huyền Trân Công Chúa, Hòa Hải","districtName":"Ngũ Hành Sơn","rating":4.6,"reviewCount":1890,"imageUrl":"https://images.unsplash.com/photo-1528127269322-539801943592?w=1200&q=80","priceText":"Từ 40.000đ","detailUrl":"/places/99","reason":"Thời lượng trong dữ liệu: 120 phút"},"id":"item_8e5e0eade367eedf","durationMinutes":120,"estimatedCost":80000}]},{"label":"Trưa","time":"12:00–14:30","items":[{"title":"12:00 · Ăn trưa","detail":"Gợi ý quán ăn trên hành trình · Hải Châu · Chưa cập nhật giá","place":{"placeId":2,"name":"Bánh Xèo Bà Ba","placeType":"RESTAURANT","address":"Đường Trưng Nữ Vương","districtName":"Hải Châu","rating":4.9,"reviewCount":2098,"imageUrl":"https://images.unsplash.com/photo-1600850056064-a8b380df8395?w=600&q=80","priceText":null,"detailUrl":"/places/2","reason":"Gợi ý quán ăn trên hành trình","menuItems":[]},"id":"item_7dc59df9adfb2748","durationMinutes":60,"estimatedCost":null},{"kind":"rest","title":"13:00 · Nghỉ trưa","detail":"Dành thời gian nghỉ, không ghép nhiều điểm liên tục.","id":"item_1c1e01fffe1930c0"}]},{"label":"Chiều","time":"15:00–18:00","items":[{"title":"15:00 · Tham quan & check-in","detail":"Gợi ý theo khoảng thời gian còn lại · Hải Châu · Từ 60.000đ","place":{"placeId":101,"name":"Bảo Tàng Điêu Khắc Chăm Đà Nẵng","placeType":"ATTRACTION","address":"Số 02 Đường 2 Tháng 9, Bình Hiên","districtName":"Hải Châu","rating":4.5,"reviewCount":980,"imageUrl":"https://images.unsplash.com/photo-1544644181-1484b3fdfc62?w=1200&q=80","priceText":"Từ 60.000đ","detailUrl":"/places/101","reason":"Gợi ý theo khoảng thời gian còn lại"},"id":"item_cff659fd4b41734b","durationMinutes":90,"estimatedCost":120000}]},{"label":"Tối","time":"18:30–21:00","items":[{"title":"18:30 · Ăn tối","detail":"Gợi ý quán ăn; giờ phục vụ cần kiểm tra · Hải Châu · 60.000–75.000đ/món","place":{"placeId":92,"name":"Bánh Xèo Bà Dưỡng","placeType":"RESTAURANT","address":"K280/23 Hoàng Diệu, Bình Hiên","districtName":"Hải Châu","rating":4.9,"reviewCount":2450,"imageUrl":"https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=1200&q=80","priceText":"60.000–75.000đ/món","detailUrl":"/places/92","reason":"Gợi ý quán ăn; giờ phục vụ cần kiểm tra","menuItems":[{"id":63,"name":"Bánh Xèo Tôm Thịt Đặc Biệt","price":65000},{"id":64,"name":"Nem Lụi Nướng Than Hoa","price":60000},{"id":65,"name":"Bò Cuộn Lá Lốt Nướng","price":75000}]},"id":"item_79cd3c9cebebdae1","durationMinutes":60,"estimatedCost":null},{"kind":"rest","title":"20:00 · Nghỉ ngơi","detail":"Dành thời gian tự do hoặc trở về nghỉ.","id":"item_8ead6463a7a6899e"}]}]}],"groups":[{"title":"Điểm tham quan & check-in","places":[{"placeId":102,"name":"Bãi Biển Mỹ Khê","placeType":"ATTRACTION","address":"Đường Võ Nguyên Giáp, Phước Mỹ","districtName":"Sơn Trà","rating":4.9,"reviewCount":5120,"imageUrl":"https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1200&q=80","priceText":"Miễn phí","detailUrl":"/places/102","reason":"Có trong lịch đề xuất · Sơn Trà · Miễn phí"},{"placeId":100,"name":"Cầu Rồng & Cầu Tình Yêu Đà Nẵng","placeType":"ATTRACTION","address":"Đường Nguyễn Văn Linh nối dài Trần Hưng Đạo","districtName":"Hải Châu","rating":4.8,"reviewCount":4200,"imageUrl":"https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=1200&q=80","priceText":"Miễn phí","detailUrl":"/places/100","reason":"Có trong lịch đề xuất · Hải Châu · Miễn phí"},{"placeId":97,"name":"Sun World Bà Nà Hills","placeType":"ATTRACTION","address":"Tuyến cáp treo Bà Nà - Suối Mơ, Thôn An Sơn, Hòa Ninh","districtName":"Hòa Vang","rating":4.8,"reviewCount":3450,"imageUrl":"https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=1200&q=80","priceText":"Từ 900.000đ","detailUrl":"/places/97","reason":"Có trong lịch đề xuất · Hòa Vang · Từ 900.000đ"}]},{"title":"Ẩm thực gợi ý","places":[{"placeId":3,"name":"Cao Lầu Hội An Giao Lưu","placeType":"RESTAURANT","address":"Đường Phạm Văn Đồng","districtName":"Sơn Trà","rating":4.7,"reviewCount":543,"imageUrl":"https://images.unsplash.com/photo-1551326844-4df70f78d0e9?w=600&q=80","priceText":null,"detailUrl":"/places/3","reason":"Gợi ý từ dữ liệu quán ăn · Sơn Trà · Chưa cập nhật giá","menuItems":[]},{"placeId":1,"name":"Hải Sản Tươi Sống Mỹ Khê","placeType":"RESTAURANT","address":"280 Đường Võ Nguyên Giáp, Phước Mỹ","districtName":"Ngũ Hành Sơn","rating":4.8,"reviewCount":1250,"imageUrl":"https://images.unsplash.com/photo-1559847844-5315695dadae?w=1200&q=80","priceText":"45.000–500.000đ/món","detailUrl":"/places/1","reason":"Gợi ý từ dữ liệu quán ăn · Ngũ Hành Sơn · 45.000–500.000đ/món","menuItems":[{"id":18,"name":"Mực Một Nắng Nướng Sa Tế","price":180000},{"id":19,"name":"Tôm Hùm Nướng Bơ Tỏi","price":350000},{"id":20,"name":"Cua Huỳnh Đế Hấp Sả","price":500000}]},{"placeId":7,"name":"Nhà hàng Mì Quảng Tú Quán","placeType":"RESTAURANT","address":"123 Trần Cao Vân, Hải Châu, Đà Nẵng","districtName":"Hải Châu","rating":0,"reviewCount":0,"imageUrl":null,"priceText":null,"detailUrl":"/places/7","reason":"Gợi ý từ dữ liệu quán ăn · Hải Châu · Chưa cập nhật giá","menuItems":[]}]},{"title":"Lưu trú để bạn cân nhắc","places":[{"placeId":370,"name":"Furama Resort Danang","placeType":"ACCOMMODATION","address":"103–105 Võ Nguyên Giáp, phường Ngũ Hành Sơn, Đà Nẵng","districtName":"Ngũ Hành Sơn","rating":0,"reviewCount":0,"imageUrl":"/places/real-stays/furama-resort-danang.jpg","priceText":null,"stayFacts":{"hours":{"checkIn":"14:00","checkOut":"11:00","sourceUrl":"https://furamavietnam.com/rack-rate-public-rate/","checkedOn":"2026-11-05"},"rooms":[],"publicRates":[{"roomName":"Garden Superior","nightlyVnd":8186000,"includedGuests":2,"validFrom":"2026-01-01","validTo":"2026-12-31","conditions":"Giá niêm yết VND/phòng/đêm gồm phí phục vụ 5% và VAT; có thể có ngày không áp dụng, phụ thu và bữa tối bắt buộc dịp lễ. Số khách gồm trong giá không phải sức chứa tối đa. Chưa xác nhận phòng trống hoặc báo giá theo ngày ở.","sourceUrl":"https://furamavietnam.com/rack-rate-public-rate/","checkedOn":"2026-11-05"}],"notices":["Giá niêm yết công khai không phải báo giá đặt phòng; cần xác nhận theo ngày ở, số khách và phụ thu."]},"detailUrl":"/places/370","reason":"Cần xác nhận phòng trống · Ngũ Hành Sơn · Chưa cập nhật giá"},{"placeId":371,"name":"Hilton Da Nang","placeType":"ACCOMMODATION","address":"50 Bạch Đằng, phường Hải Châu, Đà Nẵng","districtName":"Hải Châu","rating":0,"reviewCount":0,"imageUrl":null,"priceText":null,"stayFacts":{"hours":{"checkIn":"15:00","checkOut":"12:00","sourceUrl":"https://www.hilton.com/en/hotels/daddvhi-hilton-da-nang/","checkedOn":"2026-11-05"},"rooms":[],"publicRates":[],"notices":["Giá phòng cần tra theo ngày ở và số khách; chưa tích hợp tồn phòng trực tiếp."]},"detailUrl":"/places/371","reason":"Cần xác nhận phòng trống · Hải Châu · Chưa cập nhật giá"}]}],"costs":{"accommodation":null,"tickets":2000000,"knownSubtotal":2000000,"foodAllowance":null,"remaining":null,"roomNote":"Chưa đủ thông tin khách, giá phòng hoặc sức chứa để tính tiền lưu trú."},"notes":["Chưa xác nhận phạm vi ngân sách có bao gồm vé máy bay/tàu, ăn uống, lưu trú hoặc di chuyển hay không. Các khoản chưa có giá vẫn là chưa xác định; mình không kết luận đủ tiền trọn chuyến.","Mọi giờ trong lịch theo giờ Đà Nẵng (UTC+7). Nếu giờ vé theo múi giờ khác, bạn cần xác nhận giờ địa phương trước khi dùng lịch.","Các khung giờ là lịch đề xuất, không phải giờ mở cửa. Hãy xác nhận giờ hoạt động và thời tiết trước khi đi.","Chưa đủ giờ đến/về; các buổi chưa có giới hạn thời gian chỉ là bản phác thảo.","Mình ưu tiên ghép điểm gần nhau khi có tọa độ; đây chưa phải tuyến đường hay thời gian di chuyển thực tế. Bạn có thể bấm Chỉ đường ở từng điểm.","Giá nhà hàng là giá món đang bán, không phải chi phí một bữa cho cả nhóm. Di chuyển, đồ uống, phụ thu và các khoản chưa có giá chưa được cộng vào phần đã biết.","Đã xếp 5/6 điểm tham quan tối đa theo nhịp đi; số buổi thực tế còn phụ thuộc giờ đến/về. Không ghép thêm điểm quá xa hoặc kéo dài lịch để lấp chỗ trống."]},"quickReplies":["Đổi sang các điểm tham quan miễn phí","Ưu tiên điểm check-in chụp hình","Đổi khách sạn tiết kiệm hơn"],"actionLink":{"text":"Mở công cụ tạo và lưu lịch trình","url":"/lich-trinh/tao-moi"},"createdAt":"2026-11-09T13:33:52.999Z"}');
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (65, 35, 'USER', N'ngày mai tôi ra đã nẵng du lịch bạn hãy lên lịch trình', '2026-11-19 11:51:16.049', NULL);
INSERT INTO [dbo].[chat_messages] ([message_id], [session_id], [sender], [content], [created_at], [dto_json]) VALUES (66, 35, 'AI', N'Gô hiểu bạn muốn kết hợp tham quan, ăn uống. Gô tách từng nhóm bên dưới để giữ đủ nhu cầu. Đây là các lựa chọn tham khảo; chưa phải lịch trình hoặc xác nhận đủ tiền cả chuyến.
DANANGGO_ADVISOR:{"stayId":null,"excludedStayIds":[],"dietaryRestricted":false,"dialogue":{"context":{"days":null,"nights":null,"guests":null,"budget":null,"reserve":null,"hasLodging":null,"dayUse":null,"budgetScope":null,"startDate":"2026-11-20","district":null,"transport":null,"arrivalTime":null,"departureTime":null,"dietaryRestrictions":[],"preferences":[],"excludedPlaces":[]},"needs":["sight","food"],"pendingQuestions":[],"profilePending":[],"sessionPreferences":[],"ignoreSaved":false}}', '2026-11-19 11:51:16.260', N'{"id":"ai_64a85e91-16b8-43d7-b68a-8765f57b2949","sender":"AI","content":"Gô hiểu bạn muốn kết hợp tham quan, ăn uống. Gô tách từng nhóm bên dưới để giữ đủ nhu cầu. Đây là các lựa chọn tham khảo; chưa phải lịch trình hoặc xác nhận đủ tiền cả chuyến.","intent":"ITINERARY","secondaryIntents":["SIGHT","FOOD"],"needsClarification":false,"questions":[],"confirmedContext":{"days":null,"nights":null,"guests":null,"budget":null,"reserve":null,"hasLodging":null,"dayUse":null,"budgetScope":null,"startDate":"2026-11-20","district":null,"transport":null,"arrivalTime":null,"departureTime":null,"dietaryRestrictions":[],"preferences":[],"excludedPlaces":[]},"profileSuggestions":[],"sources":[],"warnings":["Các nhóm tham khảo chưa phải gói dịch vụ, báo giá theo ngày hoặc xác nhận đặt chỗ."],"recommendationGroups":[{"category":"sight","title":"Tham quan & check-in","places":[{"placeId":102,"name":"Bãi Biển Mỹ Khê","placeType":"ATTRACTION","address":"Đường Võ Nguyên Giáp, Phước Mỹ","districtName":"Sơn Trà","rating":4.9,"reviewCount":5120,"imageUrl":"https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1200&q=80","priceText":"Miễn phí","detailUrl":"/places/102","reason":"Tham quan & check-in · Sơn Trà · Miễn phí"},{"placeId":98,"name":"Bán Đảo Sơn Trà & Chùa Linh Ứng","placeType":"ATTRACTION","address":"Bán đảo Sơn Trà, Phường Thọ Quang","districtName":"Sơn Trà","rating":4.9,"reviewCount":2980,"imageUrl":"https://images.unsplash.com/photo-1570789210967-2cac24afeb00?w=1200&q=80","priceText":"Miễn phí","detailUrl":"/places/98","reason":"Tham quan & check-in · Sơn Trà · Miễn phí"},{"placeId":100,"name":"Cầu Rồng & Cầu Tình Yêu Đà Nẵng","placeType":"ATTRACTION","address":"Đường Nguyễn Văn Linh nối dài Trần Hưng Đạo","districtName":"Hải Châu","rating":4.8,"reviewCount":4200,"imageUrl":"https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=1200&q=80","priceText":"Miễn phí","detailUrl":"/places/100","reason":"Tham quan & check-in · Hải Châu · Miễn phí"}],"notice":"Giá vé, thời lượng và giờ hoạt động cần đối chiếu trước khi đi."},{"category":"food","title":"Ẩm thực & món ăn","places":[{"placeId":92,"name":"Bánh Xèo Bà Dưỡng","placeType":"RESTAURANT","address":"K280/23 Hoàng Diệu, Bình Hiên","districtName":"Hải Châu","rating":4.9,"reviewCount":2450,"imageUrl":"https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=1200&q=80","priceText":"60.000–75.000đ/món","detailUrl":"/places/92","reason":"Ẩm thực & món ăn · Hải Châu · 60.000–75.000đ/món","menuItems":[{"id":63,"name":"Bánh Xèo Tôm Thịt Đặc Biệt","price":65000},{"id":64,"name":"Nem Lụi Nướng Than Hoa","price":60000},{"id":65,"name":"Bò Cuộn Lá Lốt Nướng","price":75000}]},{"placeId":2,"name":"Bánh Xèo Bà Ba","placeType":"RESTAURANT","address":"Đường Trưng Nữ Vương","districtName":"Hải Châu","rating":4.9,"reviewCount":2098,"imageUrl":"https://images.unsplash.com/photo-1600850056064-a8b380df8395?w=600&q=80","priceText":null,"detailUrl":"/places/2","reason":"Ẩm thực & món ăn · Hải Châu · Chưa cập nhật giá","menuItems":[]},{"placeId":95,"name":"Bún Chả Cá Hờn","placeType":"RESTAURANT","address":"113/3 Nguyễn Chí Thanh, Hải Châu 1","districtName":"Hải Châu","rating":4.8,"reviewCount":1780,"imageUrl":"https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=1200&q=80","priceText":"40.000–45.000đ/món","detailUrl":"/places/95","reason":"Ẩm thực & món ăn · Hải Châu · 40.000–45.000đ/món","menuItems":[{"id":72,"name":"Bún Chả Cá Thu Đặc Biệt","price":45000},{"id":73,"name":"Bún Cá Ngừ Đại Dương","price":40000}]}],"notice":"Giá là giá món trong catalog, không phải tổng hóa đơn một bữa. Tên quán/món không xác minh thành phần hoặc giờ đang phục vụ; xem menu tại trang chi tiết."}],"quickReplies":["Ưu tiên điểm tham quan miễn phí","Gợi ý món ăn địa phương"],"createdAt":"2026-11-19T11:51:16.255Z"}');
GO
SET IDENTITY_INSERT [dbo].[chat_messages] OFF;
GO

/****** Data for Table [dbo].[chat_sessions] (31 rows) ******/
SET IDENTITY_INSERT [dbo].[chat_sessions] ON;
GO
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (1, 1, '2026-11-03 13:55:47.503');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (2, 1, '2026-11-03 13:56:27.508');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (3, 1, '2026-11-03 14:06:56.671');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (4, 1, '2026-11-03 14:07:32.540');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (5, 1, '2026-11-03 14:14:43.804');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (6, 1, '2026-11-03 14:14:50.695');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (7, 1, '2026-11-03 14:15:46.837');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (8, 1, '2026-11-03 14:15:55.236');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (9, 1, '2026-11-03 14:16:00.789');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (10, 1, '2026-11-03 14:17:30.296');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (11, 1, '2026-11-03 14:17:39.512');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (12, 1, '2026-11-03 14:18:40.735');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (13, 1, '2026-11-03 14:19:10.648');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (14, 1, '2026-11-03 14:35:37.851');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (15, 1, '2026-11-03 14:36:01.178');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (16, 1, '2026-11-03 14:39:34.696');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (17, 1, '2026-11-03 14:39:38.276');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (18, 1, '2026-11-03 14:40:59.558');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (19, 1, '2026-11-03 14:43:44.951');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (20, 1, '2026-11-03 14:43:48.477');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (21, 1, '2026-11-03 14:43:52.022');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (22, 1, '2026-11-03 14:43:55.417');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (23, 1, '2026-11-03 14:43:58.919');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (24, 1, '2026-11-03 14:44:54.002');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (25, 1, '2026-11-03 14:45:00.027');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (26, 1, '2026-11-03 14:45:06.223');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (27, 1, '2026-11-03 14:45:12.201');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (28, 1, '2026-11-03 14:45:18.106');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (33, 299, '2026-11-05 11:55:40.588');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (34, 340, '2026-11-09 13:33:52.828');
INSERT INTO [dbo].[chat_sessions] ([session_id], [user_id], [started_at]) VALUES (35, 299, '2026-11-19 11:51:15.992');
GO
SET IDENTITY_INSERT [dbo].[chat_sessions] OFF;
GO

/****** Data for Table [dbo].[partner_subscriptions] (4 rows) ******/
SET IDENTITY_INSERT [dbo].[partner_subscriptions] ON;
GO
INSERT INTO [dbo].[partner_subscriptions] ([subscription_id], [transaction_code], [partner_id], [package_id], [package_name], [duration_months], [price], [subscription_status], [payment_status], [payment_method], [payment_reference], [payment_proof_note], [payment_submitted_at], [start_date], [end_date], [created_at], [confirmed_by], [confirmed_at], [rejection_reason], [is_renewal], [renewed_from_id]) VALUES (1, N'DNG-UI-87-PENDING', 87, 1, N'Gói 1 tháng', 1, 500000, N'PENDING', N'PENDING', N'BANK_TRANSFER', N'UI-SEED-PENDING', N'UI sample seed; safe to remove by DNG-UI transaction code prefix.', '2026-10-23 04:25:14.304', NULL, NULL, '2026-10-23 04:25:14.304', NULL, NULL, NULL, 0, NULL);
INSERT INTO [dbo].[partner_subscriptions] ([subscription_id], [transaction_code], [partner_id], [package_id], [package_name], [duration_months], [price], [subscription_status], [payment_status], [payment_method], [payment_reference], [payment_proof_note], [payment_submitted_at], [start_date], [end_date], [created_at], [confirmed_by], [confirmed_at], [rejection_reason], [is_renewal], [renewed_from_id]) VALUES (2, N'DNG-UI-87-REJECTED', 87, 2, N'Gói 6 tháng', 6, 2500000, N'REJECTED', N'REJECTED', N'BANK_TRANSFER', NULL, N'UI sample seed; safe to remove by DNG-UI transaction code prefix.', '2026-10-23 04:25:14.304', NULL, NULL, '2026-10-23 04:25:14.304', NULL, '2026-10-23 04:25:14.304', N'UI sample rejection', 0, NULL);
INSERT INTO [dbo].[partner_subscriptions] ([subscription_id], [transaction_code], [partner_id], [package_id], [package_name], [duration_months], [price], [subscription_status], [payment_status], [payment_method], [payment_reference], [payment_proof_note], [payment_submitted_at], [start_date], [end_date], [created_at], [confirmed_by], [confirmed_at], [rejection_reason], [is_renewal], [renewed_from_id]) VALUES (3, N'DNG-UI-87-ACTIVE', 87, 3, N'Gói 1 năm', 12, 4500000, N'ACTIVE', N'PAID', N'BANK_TRANSFER', NULL, N'UI sample seed; safe to remove by DNG-UI transaction code prefix.', '2026-10-23 04:25:14.309', '2026-10-13 04:25:14.309', '2027-10-23 04:25:14.309', '2026-10-23 04:25:14.309', NULL, '2026-10-23 04:25:14.309', NULL, 0, NULL);
INSERT INTO [dbo].[partner_subscriptions] ([subscription_id], [transaction_code], [partner_id], [package_id], [package_name], [duration_months], [price], [subscription_status], [payment_status], [payment_method], [payment_reference], [payment_proof_note], [payment_submitted_at], [start_date], [end_date], [created_at], [confirmed_by], [confirmed_at], [rejection_reason], [is_renewal], [renewed_from_id]) VALUES (4, N'DNG-SEED-PTN-166', 166, 3, N'Gói Đối Tác VIP 1 Năm', 12, 12000000, N'ACTIVE', N'PAID', N'BANK_TRANSFER', NULL, NULL, NULL, '2026-11-09 11:31:23.953', '2027-11-09 11:31:23.953', '2026-11-09 11:31:23.956', NULL, '2026-11-09 11:31:23.953', NULL, 0, NULL);
GO
SET IDENTITY_INSERT [dbo].[partner_subscriptions] OFF;
GO

/****** Data for Table [dbo].[public_place_provenance] (5 rows) ******/
INSERT INTO [dbo].[public_place_provenance] ([place_id], [facts_json], [updated_at]) VALUES (370, N'{"verifiedFields":["name","address","phone","website"],"key":"furama-resort-danang","name":"Furama Resort Danang","kind":"RESORT","address":"103–105 Võ Nguyên Giáp, phường Ngũ Hành Sơn, Đà Nẵng","legacyDistrict":"Ngũ Hành Sơn","phone":"+842363847333","website":"https://furamavietnam.com/","summary":"Khu nghỉ dưỡng trên tuyến đường biển Võ Nguyên Giáp tại khu vực Ngũ Hành Sơn.","sources":["https://furamavietnam.com/the-resort/contact-us/"],"checkedOn":"2026-11-04","image":{"path":"/places/real-stays/furama-resort-danang.jpg","source":"https://furamavietnam.com/wp-content/uploads/2024/07/Furama-Resort-Danang-Accommodation.jpg","checkedOn":"2026-10-24"},"notVerifiedByThisImport":["latitude","longitude","room_prices","room_capacity","availability","ratings","payment_methods"],"legacyDistrictNote":"Ánh xạ vào danh mục khu vực hiện có của dự án; không thay đổi tên đơn vị hành chính mới trong địa chỉ nguồn."}', '2026-11-04 23:49:04.404');
INSERT INTO [dbo].[public_place_provenance] ([place_id], [facts_json], [updated_at]) VALUES (371, N'{"verifiedFields":["name","address","phone","website"],"key":"hilton-da-nang","name":"Hilton Da Nang","kind":"HOTEL","address":"50 Bạch Đằng, phường Hải Châu, Đà Nẵng","legacyDistrict":"Hải Châu","phone":"+842363874000","website":"https://www.hilton.com/en/hotels/daddvhi-hilton-da-nang/","summary":"Khách sạn trên đường Bạch Đằng, khu vực trung tâm bên sông Hàn.","sources":["https://www.hilton.com/en/hotels/daddvhi-hilton-da-nang/"],"checkedOn":"2026-11-04","notVerifiedByThisImport":["latitude","longitude","room_prices","room_capacity","availability","ratings","payment_methods"],"legacyDistrictNote":"Ánh xạ vào danh mục khu vực hiện có của dự án; không thay đổi tên đơn vị hành chính mới trong địa chỉ nguồn."}', '2026-11-04 23:49:04.409');
INSERT INTO [dbo].[public_place_provenance] ([place_id], [facts_json], [updated_at]) VALUES (372, N'{"verifiedFields":["name","address","phone","website"],"key":"hyatt-regency-danang","name":"Hyatt Regency Danang Resort and Spa","kind":"RESORT","address":"5 Trường Sa, phường Ngũ Hành Sơn, Đà Nẵng","legacyDistrict":"Ngũ Hành Sơn","phone":"+842363981234","website":"https://www.hyatt.com/hyatt-regency/en-US/danhr-hyatt-regency-danang-resort-and-spa/hotel-info","summary":"Khu nghỉ dưỡng tại số 5 Trường Sa, khu vực Ngũ Hành Sơn, Đà Nẵng.","sources":["https://www.hyatt.com/hyatt-regency/en-US/danhr-hyatt-regency-danang-resort-and-spa/hotel-info"],"checkedOn":"2026-11-04","notVerifiedByThisImport":["latitude","longitude","room_prices","room_capacity","availability","ratings","payment_methods"],"legacyDistrictNote":"Ánh xạ vào danh mục khu vực hiện có của dự án; không thay đổi tên đơn vị hành chính mới trong địa chỉ nguồn."}', '2026-11-04 23:49:04.409');
INSERT INTO [dbo].[public_place_provenance] ([place_id], [facts_json], [updated_at]) VALUES (373, N'{"verifiedFields":["name","address","phone","website"],"key":"haian-beach-hotel-spa","name":"HAIAN Beach Hotel & Spa","kind":"HOTEL","address":"278 Võ Nguyên Giáp, Đà Nẵng","legacyDistrict":"Ngũ Hành Sơn","phone":"+842362228666","website":"https://haianbeachhotelspa.com/","summary":"Khách sạn trên đường Võ Nguyên Giáp, khu vực biển Mỹ Khê; website cơ sở có thông tin về phòng hướng biển.","sources":["https://haianbeachhotelspa.com/vi/trang-chu/","https://haianbeachhotelspa.com/vi/accommodation/beachfront-oasis-2/"],"checkedOn":"2026-11-04","image":{"path":"/places/real-stays/haian-beach-hotel-spa.webp","source":"https://haianbeachhotelspa.com/wp-content/uploads/2023/11/Image-Home-HAB.webp","checkedOn":"2026-10-24"},"notVerifiedByThisImport":["latitude","longitude","room_prices","room_capacity","availability","ratings","payment_methods"],"legacyDistrictNote":"Ánh xạ vào danh mục khu vực hiện có của dự án; không thay đổi tên đơn vị hành chính mới trong địa chỉ nguồn."}', '2026-11-04 23:49:04.414');
INSERT INTO [dbo].[public_place_provenance] ([place_id], [facts_json], [updated_at]) VALUES (374, N'{"verifiedFields":["name","address","phone","website"],"key":"sala-danang-beach","name":"Sala Danang Beach Hotel","kind":"HOTEL","address":"36–38 Lâm Hoành, phường An Hải, Đà Nẵng","legacyDistrict":"Sơn Trà","phone":"+842363658555","website":"https://salahotelgroup.com/khachsansaladanangbeach/","summary":"Khách sạn trên đường Lâm Hoành, khu vực biển Mỹ Khê; website cơ sở giới thiệu các hạng phòng có hướng nhìn ra biển.","sources":["https://salahotelgroup.com/en/contact/","https://salahotelgroup.com/khachsansaladanangbeach/"],"checkedOn":"2026-11-04","image":{"path":"/places/real-stays/sala-danang-beach.jpg","source":"https://salahotelgroup.com/wp-content/uploads/2025/09/DJI_0152-HDR-edit-V3-copy-2-e1758767134913.jpg","checkedOn":"2026-10-24"},"notVerifiedByThisImport":["latitude","longitude","room_prices","room_capacity","availability","ratings","payment_methods"],"legacyDistrictNote":"Ánh xạ vào danh mục khu vực hiện có của dự án; không thay đổi tên đơn vị hành chính mới trong địa chỉ nguồn."}', '2026-11-04 23:49:04.414');
GO

/****** Data for Table [dbo].[public_stay_details] (5 rows) ******/
INSERT INTO [dbo].[public_stay_details] ([place_id], [facts_json], [updated_at]) VALUES (370, N'{"key":"furama-resort-danang","hours":{"checkIn":"14:00","checkOut":"11:00","sourceUrl":"https://furamavietnam.com/rack-rate-public-rate/","checkedOn":"2026-11-05"},"rooms":[],"publicRates":[{"roomName":"Garden Superior","nightlyVnd":8186000,"includedGuests":2,"validFrom":"2026-01-01","validTo":"2026-12-31","conditions":"Giá niêm yết VND/phòng/đêm gồm phí phục vụ 5% và VAT; có thể có ngày không áp dụng, phụ thu và bữa tối bắt buộc dịp lễ. Số khách gồm trong giá không phải sức chứa tối đa. Chưa xác nhận phòng trống hoặc báo giá theo ngày ở.","sourceUrl":"https://furamavietnam.com/rack-rate-public-rate/","checkedOn":"2026-11-05"}],"notices":["Giá niêm yết công khai không phải báo giá đặt phòng; cần xác nhận theo ngày ở, số khách và phụ thu."]}', '2026-11-04 23:46:34.001');
INSERT INTO [dbo].[public_stay_details] ([place_id], [facts_json], [updated_at]) VALUES (371, N'{"key":"hilton-da-nang","coordinates":{"latitude":16.07259,"longitude":108.22441,"note":"Vị trí tòa nhà tham khảo từ OpenStreetMap qua Mapcarta; không xác nhận cổng đón khách.","sourceUrl":"https://mapcarta.com/36332298","checkedOn":"2026-11-05"},"hours":{"checkIn":"15:00","checkOut":"12:00","sourceUrl":"https://www.hilton.com/en/hotels/daddvhi-hilton-da-nang/","checkedOn":"2026-11-05"},"rooms":[],"publicRates":[],"notices":["Giá phòng cần tra theo ngày ở và số khách; chưa tích hợp tồn phòng trực tiếp."]}', '2026-11-04 23:46:34.006');
INSERT INTO [dbo].[public_stay_details] ([place_id], [facts_json], [updated_at]) VALUES (372, N'{"key":"hyatt-regency-danang","coordinates":{"latitude":16.01261,"longitude":108.26374,"note":"Vị trí khu nghỉ dưỡng tham khảo từ OpenStreetMap qua Mapcarta; không xác nhận cổng đón khách.","sourceUrl":"https://mapcarta.com/32900158","checkedOn":"2026-11-05"},"rooms":[{"name":"Phòng khách sạn tiêu chuẩn","occupancyText":"Tiêu chuẩn 2 người lớn và 1 trẻ dưới 12 tuổi; gia đình 4 người được khuyến nghị 2 phòng hoặc căn hộ 2 phòng ngủ. Không quy đổi trẻ em thành người lớn.","sourceUrl":"https://www.hyatt.com/hyatt-regency/en-US/danhr-hyatt-regency-danang-resort-and-spa/faqs","checkedOn":"2026-11-05"}],"publicRates":[],"notices":["Giá và khả năng kê giường phụ phải xác nhận theo hạng phòng; không suy ra sức chứa từ số giường."]}', '2026-11-04 23:46:34.011');
INSERT INTO [dbo].[public_stay_details] ([place_id], [facts_json], [updated_at]) VALUES (373, N'{"key":"haian-beach-hotel-spa","coordinates":{"latitude":16.0530442,"longitude":108.2475282,"note":"Tọa độ ghim địa điểm trong liên kết Google Maps do website khách sạn công bố; không dùng tâm khung bản đồ.","sourceUrl":"https://haianbeachhotelspa.com/vi/khach-san-view-bien/","checkedOn":"2026-11-05"},"rooms":[],"publicRates":[],"notices":["Nguồn công bố giờ nhận/trả phòng có mâu thuẫn; cần xác nhận trực tiếp với khách sạn trước khi lên lịch.","Chưa xác minh giá phòng và sức chứa từng hạng phòng."]}', '2026-11-04 23:46:34.011');
INSERT INTO [dbo].[public_stay_details] ([place_id], [facts_json], [updated_at]) VALUES (374, N'{"key":"sala-danang-beach","rooms":[{"name":"Superior Partial Sea View","occupancyText":"Tối đa 2 khách; không mặc định có giường phụ.","sourceUrl":"https://salahotelgroup.com/rooms/superior-partial-sea-view/","checkedOn":"2026-11-05"},{"name":"Family Suite Panaromic View","occupancyText":"Tối đa 4 khách; gồm 1 giường đôi và 2 giường đơn.","sourceUrl":"https://salahotelgroup.com/rooms/family-suite-panaromic-view/","checkedOn":"2026-11-05"}],"publicRates":[],"notices":["Chưa đủ nguồn xác nhận tọa độ ghim và giờ nhận/trả phòng.","Giá và phòng trống chỉ được xác nhận sau khi cơ sở kiểm tra yêu cầu đặt phòng."]}', '2026-11-04 23:46:34.016');
GO

/****** Data for Table [dbo].[survey_answer_options] (26 rows) ******/
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (33, 1);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (34, 7);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (35, 11);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (36, 16);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (37, 81);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (38, 82);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (40, 89);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (43, 96);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (53, 104);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (54, 110);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (55, 114);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (100, 1);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (101, 7);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (102, 16);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (131, 1);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (132, 9);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (133, 17);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (140, 1);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (141, 7);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (142, 16);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (149, 1);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (150, 7);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (151, 18);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (158, 1);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (159, 7);
INSERT INTO [dbo].[survey_answer_options] ([answer_id], [option_id]) VALUES (160, 16);
GO

/****** Data for Table [dbo].[survey_appreciation_deliveries] (5 rows) ******/
SET IDENTITY_INSERT [dbo].[survey_appreciation_deliveries] ON;
GO
INSERT INTO [dbo].[survey_appreciation_deliveries] ([delivery_id], [response_id], [certificate_code], [email_hash], [masked_email], [recipient_name], [origin_label], [stay_duration_label], [satisfaction_score], [nps_score], [reward_code], [delivery_status], [created_at], [sent_at]) VALUES (5, 18, 'DNG-2026-0018-8389', 'fa9d534a405d47bee09ea4a6bb27a8f37e0eeb15d2dc60e88708a63d74cdd400', N'va**********@gmail.com', N'Trần văn tú', N'Đà Nẵng', N'1 - 2 ngày', 5, 10, 'TRIAN-DNG-85DEBA', 'DEV_LOGGED', '2026-11-17 07:03:01.204', '2026-11-17 07:03:01.204');
INSERT INTO [dbo].[survey_appreciation_deliveries] ([delivery_id], [response_id], [certificate_code], [email_hash], [masked_email], [recipient_name], [origin_label], [stay_duration_label], [satisfaction_score], [nps_score], [reward_code], [delivery_status], [created_at], [sent_at]) VALUES (8, 23, 'DNG-2026-0023-BEDE', 'fa9d534a405d47bee09ea4a6bb27a8f37e0eeb15d2dc60e88708a63d74cdd400', N'va**********@gmail.com', N'Trần văn tú', N'Quảng Nam', N'5 - 7 ngày', 5, 10, 'TRIAN-DNG-650642', 'DEV_LOGGED', '2026-11-17 07:37:54.904', '2026-11-17 07:37:54.904');
INSERT INTO [dbo].[survey_appreciation_deliveries] ([delivery_id], [response_id], [certificate_code], [email_hash], [masked_email], [recipient_name], [origin_label], [stay_duration_label], [satisfaction_score], [nps_score], [reward_code], [delivery_status], [created_at], [sent_at]) VALUES (9, 24, 'DNG-2026-0024-D575', 'fa9d534a405d47bee09ea4a6bb27a8f37e0eeb15d2dc60e88708a63d74cdd400', N'va**********@gmail.com', N'Tú Có Ny', N'Đà Nẵng', N'1 - 2 ngày', 4, 9, 'TRIAN-DNG-CDAF58', 'DEV_LOGGED', '2026-11-17 11:31:17.485', '2026-11-17 11:31:17.485');
INSERT INTO [dbo].[survey_appreciation_deliveries] ([delivery_id], [response_id], [certificate_code], [email_hash], [masked_email], [recipient_name], [origin_label], [stay_duration_label], [satisfaction_score], [nps_score], [reward_code], [delivery_status], [created_at], [sent_at]) VALUES (10, 25, 'DNG-2026-0025-EA65', 'fa9d534a405d47bee09ea4a6bb27a8f37e0eeb15d2dc60e88708a63d74cdd400', N'va**********@gmail.com', N'tu tran', N'Thừa Thiên Huế', N'1 - 2 ngày', 5, 10, 'TRIAN-DNG-C0726F', 'DEV_LOGGED', '2026-11-17 11:34:27.260', '2026-11-17 11:34:27.260');
INSERT INTO [dbo].[survey_appreciation_deliveries] ([delivery_id], [response_id], [certificate_code], [email_hash], [masked_email], [recipient_name], [origin_label], [stay_duration_label], [satisfaction_score], [nps_score], [reward_code], [delivery_status], [created_at], [sent_at]) VALUES (11, 26, 'DNG-2026-0026-98D5', 'fa9d534a405d47bee09ea4a6bb27a8f37e0eeb15d2dc60e88708a63d74cdd400', N'va**********@gmail.com', N'Trần văn tú', N'Đà Nẵng', N'1 - 2 ngày', 5, 10, 'TRIAN-DNG-13DA65', 'DEV_LOGGED', '2026-11-19 11:26:35.191', '2026-11-19 11:26:35.191');
GO
SET IDENTITY_INSERT [dbo].[survey_appreciation_deliveries] OFF;
GO

-- =====================================================================
-- RÀNG BUỘC KHÓA NGOẠI (FOREIGN KEYS) & CHECK CONSTRAINTS
-- =====================================================================
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[accommodation_amenities]') AND name = N'fk_aa_acc')
    ALTER TABLE [dbo].[accommodation_amenities] WITH CHECK ADD CONSTRAINT [fk_aa_acc] FOREIGN KEY([place_id]) REFERENCES [dbo].[accommodations] ([place_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[accommodation_amenities]') AND name = N'fk_aa_amenity')
    ALTER TABLE [dbo].[accommodation_amenities] WITH CHECK ADD CONSTRAINT [fk_aa_amenity] FOREIGN KEY([amenity_id]) REFERENCES [dbo].[amenities] ([amenity_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[accommodations]') AND name = N'fk_acc_place')
    ALTER TABLE [dbo].[accommodations] WITH CHECK ADD CONSTRAINT [fk_acc_place] FOREIGN KEY([place_id], [place_type]) REFERENCES [dbo].[places] ([place_id], [place_type]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[ai_place_vectors]') AND name = N'FK__ai_place___place__7226EDCC')
    ALTER TABLE [dbo].[ai_place_vectors] WITH CHECK ADD CONSTRAINT [FK__ai_place___place__7226EDCC] FOREIGN KEY([place_id]) REFERENCES [dbo].[places] ([place_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[ai_user_preferences]') AND name = N'FK__ai_user_p__user___05F8DC4F')
    ALTER TABLE [dbo].[ai_user_preferences] WITH CHECK ADD CONSTRAINT [FK__ai_user_p__user___05F8DC4F] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[attractions]') AND name = N'fk_attr_category')
    ALTER TABLE [dbo].[attractions] WITH CHECK ADD CONSTRAINT [fk_attr_category] FOREIGN KEY([category_id]) REFERENCES [dbo].[attraction_categories] ([category_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[attractions]') AND name = N'fk_attr_place')
    ALTER TABLE [dbo].[attractions] WITH CHECK ADD CONSTRAINT [fk_attr_place] FOREIGN KEY([place_id], [place_type]) REFERENCES [dbo].[places] ([place_id], [place_type]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[booking_items]') AND name = N'FK_booking_items_booking')
    ALTER TABLE [dbo].[booking_items] WITH CHECK ADD CONSTRAINT [FK_booking_items_booking] FOREIGN KEY([booking_id]) REFERENCES [dbo].[bookings] ([booking_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[booking_status_logs]') AND name = N'FK_status_logs_booking')
    ALTER TABLE [dbo].[booking_status_logs] WITH CHECK ADD CONSTRAINT [FK_status_logs_booking] FOREIGN KEY([booking_id]) REFERENCES [dbo].[bookings] ([booking_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[chat_message_places]') AND name = N'fk_cmp_message')
    ALTER TABLE [dbo].[chat_message_places] WITH CHECK ADD CONSTRAINT [fk_cmp_message] FOREIGN KEY([message_id]) REFERENCES [dbo].[chat_messages] ([message_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[chat_message_places]') AND name = N'fk_cmp_place')
    ALTER TABLE [dbo].[chat_message_places] WITH CHECK ADD CONSTRAINT [fk_cmp_place] FOREIGN KEY([place_id]) REFERENCES [dbo].[places] ([place_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[chat_messages]') AND name = N'fk_cm_session')
    ALTER TABLE [dbo].[chat_messages] WITH CHECK ADD CONSTRAINT [fk_cm_session] FOREIGN KEY([session_id]) REFERENCES [dbo].[chat_sessions] ([session_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[chat_sessions]') AND name = N'fk_cs_user')
    ALTER TABLE [dbo].[chat_sessions] WITH CHECK ADD CONSTRAINT [fk_cs_user] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[email_verifications]') AND name = N'FK_email_verifications_users')
    ALTER TABLE [dbo].[email_verifications] WITH CHECK ADD CONSTRAINT [FK_email_verifications_users] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[event_reminders]') AND name = N'FK__event_rem__event__795DFB40')
    ALTER TABLE [dbo].[event_reminders] WITH CHECK ADD CONSTRAINT [FK__event_rem__event__795DFB40] FOREIGN KEY([event_id]) REFERENCES [dbo].[events] ([event_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[event_reminders]') AND name = N'FK__event_rem__user___7A521F79')
    ALTER TABLE [dbo].[event_reminders] WITH CHECK ADD CONSTRAINT [FK__event_rem__user___7A521F79] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[event_submissions]') AND name = N'FK__event_sub__appro__618671AF')
    ALTER TABLE [dbo].[event_submissions] WITH CHECK ADD CONSTRAINT [FK__event_sub__appro__618671AF] FOREIGN KEY([approved_event_id]) REFERENCES [dbo].[events] ([event_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[event_submissions]') AND name = N'FK__event_sub__revie__636EBA21')
    ALTER TABLE [dbo].[event_submissions] WITH CHECK ADD CONSTRAINT [FK__event_sub__revie__636EBA21] FOREIGN KEY([reviewed_by]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[event_submissions]') AND name = N'FK__event_sub__submi__627A95E8')
    ALTER TABLE [dbo].[event_submissions] WITH CHECK ADD CONSTRAINT [FK__event_sub__submi__627A95E8] FOREIGN KEY([submitted_by]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[events]') AND name = N'FK__events__created___57FD0775')
    ALTER TABLE [dbo].[events] WITH CHECK ADD CONSTRAINT [FK__events__created___57FD0775] FOREIGN KEY([created_by]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[events]') AND name = N'FK__events__place_id__542C7691')
    ALTER TABLE [dbo].[events] WITH CHECK ADD CONSTRAINT [FK__events__place_id__542C7691] FOREIGN KEY([place_id]) REFERENCES [dbo].[places] ([place_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[favorites]') AND name = N'FK_favorites_place')
    ALTER TABLE [dbo].[favorites] WITH CHECK ADD CONSTRAINT [FK_favorites_place] FOREIGN KEY([place_id]) REFERENCES [dbo].[places] ([place_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[favorites]') AND name = N'FK_favorites_user')
    ALTER TABLE [dbo].[favorites] WITH CHECK ADD CONSTRAINT [FK_favorites_user] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[itineraries]') AND name = N'fk_itin_user')
    ALTER TABLE [dbo].[itineraries] WITH CHECK ADD CONSTRAINT [fk_itin_user] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_alternatives]') AND name = N'fk_alt_item')
    ALTER TABLE [dbo].[itinerary_alternatives] WITH CHECK ADD CONSTRAINT [fk_alt_item] FOREIGN KEY([item_id]) REFERENCES [dbo].[itinerary_items] ([item_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_alternatives]') AND name = N'fk_alt_menu')
    ALTER TABLE [dbo].[itinerary_alternatives] WITH CHECK ADD CONSTRAINT [fk_alt_menu] FOREIGN KEY([alternative_menu_item_id]) REFERENCES [dbo].[menu_items] ([menu_item_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_alternatives]') AND name = N'fk_alt_place')
    ALTER TABLE [dbo].[itinerary_alternatives] WITH CHECK ADD CONSTRAINT [fk_alt_place] FOREIGN KEY([alternative_place_id]) REFERENCES [dbo].[places] ([place_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_alternatives]') AND name = N'fk_alt_room')
    ALTER TABLE [dbo].[itinerary_alternatives] WITH CHECK ADD CONSTRAINT [fk_alt_room] FOREIGN KEY([alternative_room_type_id]) REFERENCES [dbo].[room_types] ([room_type_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_catalog_preferences]') AND name = N'FK__itinerary__place__39AD8A7F')
    ALTER TABLE [dbo].[itinerary_catalog_preferences] WITH CHECK ADD CONSTRAINT [FK__itinerary__place__39AD8A7F] FOREIGN KEY([place_id]) REFERENCES [dbo].[itinerary_catalog_places] ([id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_days]') AND name = N'fk_day_itin')
    ALTER TABLE [dbo].[itinerary_days] WITH CHECK ADD CONSTRAINT [fk_day_itin] FOREIGN KEY([itinerary_id]) REFERENCES [dbo].[itineraries] ([itinerary_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_items]') AND name = N'fk_item_day')
    ALTER TABLE [dbo].[itinerary_items] WITH CHECK ADD CONSTRAINT [fk_item_day] FOREIGN KEY([day_id]) REFERENCES [dbo].[itinerary_days] ([day_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_items]') AND name = N'fk_item_menu')
    ALTER TABLE [dbo].[itinerary_items] WITH CHECK ADD CONSTRAINT [fk_item_menu] FOREIGN KEY([menu_item_id]) REFERENCES [dbo].[menu_items] ([menu_item_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_items]') AND name = N'fk_item_mode')
    ALTER TABLE [dbo].[itinerary_items] WITH CHECK ADD CONSTRAINT [fk_item_mode] FOREIGN KEY([mode_id]) REFERENCES [dbo].[transport_modes] ([mode_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_items]') AND name = N'fk_item_place')
    ALTER TABLE [dbo].[itinerary_items] WITH CHECK ADD CONSTRAINT [fk_item_place] FOREIGN KEY([place_id]) REFERENCES [dbo].[places] ([place_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_items]') AND name = N'fk_item_room')
    ALTER TABLE [dbo].[itinerary_items] WITH CHECK ADD CONSTRAINT [fk_item_room] FOREIGN KEY([room_type_id]) REFERENCES [dbo].[room_types] ([room_type_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[menu_item_tastes]') AND name = N'fk_mit_item')
    ALTER TABLE [dbo].[menu_item_tastes] WITH CHECK ADD CONSTRAINT [fk_mit_item] FOREIGN KEY([menu_item_id]) REFERENCES [dbo].[menu_items] ([menu_item_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[menu_item_tastes]') AND name = N'fk_mit_taste')
    ALTER TABLE [dbo].[menu_item_tastes] WITH CHECK ADD CONSTRAINT [fk_mit_taste] FOREIGN KEY([taste_id]) REFERENCES [dbo].[tastes] ([taste_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[menu_items]') AND name = N'fk_menu_rest')
    ALTER TABLE [dbo].[menu_items] WITH CHECK ADD CONSTRAINT [fk_menu_rest] FOREIGN KEY([place_id]) REFERENCES [dbo].[restaurants] ([place_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[opening_hours]') AND name = N'fk_open_place')
    ALTER TABLE [dbo].[opening_hours] WITH CHECK ADD CONSTRAINT [fk_open_place] FOREIGN KEY([place_id]) REFERENCES [dbo].[places] ([place_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_profiles]') AND name = N'fk_partner_approver')
    ALTER TABLE [dbo].[partner_profiles] WITH CHECK ADD CONSTRAINT [fk_partner_approver] FOREIGN KEY([approved_by]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_profiles]') AND name = N'fk_partner_user')
    ALTER TABLE [dbo].[partner_profiles] WITH CHECK ADD CONSTRAINT [fk_partner_user] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_review_replies]') AND name = N'FK__partner_r__partn__6E565CE8')
    ALTER TABLE [dbo].[partner_review_replies] WITH CHECK ADD CONSTRAINT [FK__partner_r__partn__6E565CE8] FOREIGN KEY([partner_id]) REFERENCES [dbo].[partner_profiles] ([partner_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_review_replies]') AND name = N'FK__partner_r__revie__6D6238AF')
    ALTER TABLE [dbo].[partner_review_replies] WITH CHECK ADD CONSTRAINT [FK__partner_r__revie__6D6238AF] FOREIGN KEY([review_id]) REFERENCES [dbo].[reviews] ([review_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_subscriptions]') AND name = N'FK_partner_subscriptions_confirmed_by')
    ALTER TABLE [dbo].[partner_subscriptions] WITH CHECK ADD CONSTRAINT [FK_partner_subscriptions_confirmed_by] FOREIGN KEY([confirmed_by]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_subscriptions]') AND name = N'FK_partner_subscriptions_package')
    ALTER TABLE [dbo].[partner_subscriptions] WITH CHECK ADD CONSTRAINT [FK_partner_subscriptions_package] FOREIGN KEY([package_id]) REFERENCES [dbo].[subscription_packages] ([package_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_subscriptions]') AND name = N'FK_partner_subscriptions_partner')
    ALTER TABLE [dbo].[partner_subscriptions] WITH CHECK ADD CONSTRAINT [FK_partner_subscriptions_partner] FOREIGN KEY([partner_id]) REFERENCES [dbo].[partner_profiles] ([partner_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_subscriptions]') AND name = N'FK_partner_subscriptions_renewed_from')
    ALTER TABLE [dbo].[partner_subscriptions] WITH CHECK ADD CONSTRAINT [FK_partner_subscriptions_renewed_from] FOREIGN KEY([renewed_from_id]) REFERENCES [dbo].[partner_subscriptions] ([subscription_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[password_reset_tokens]') AND name = N'FK_password_reset_tokens_users')
    ALTER TABLE [dbo].[password_reset_tokens] WITH CHECK ADD CONSTRAINT [FK_password_reset_tokens_users] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[payments]') AND name = N'FK_payments_booking')
    ALTER TABLE [dbo].[payments] WITH CHECK ADD CONSTRAINT [FK_payments_booking] FOREIGN KEY([booking_id]) REFERENCES [dbo].[bookings] ([booking_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[place_images]') AND name = N'fk_img_place')
    ALTER TABLE [dbo].[place_images] WITH CHECK ADD CONSTRAINT [fk_img_place] FOREIGN KEY([place_id]) REFERENCES [dbo].[places] ([place_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[place_lock_logs]') AND name = N'fk_pll_locker')
    ALTER TABLE [dbo].[place_lock_logs] WITH CHECK ADD CONSTRAINT [fk_pll_locker] FOREIGN KEY([locked_by]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[place_lock_logs]') AND name = N'fk_pll_place')
    ALTER TABLE [dbo].[place_lock_logs] WITH CHECK ADD CONSTRAINT [fk_pll_place] FOREIGN KEY([place_id]) REFERENCES [dbo].[places] ([place_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[place_lock_logs]') AND name = N'fk_pll_unlocker')
    ALTER TABLE [dbo].[place_lock_logs] WITH CHECK ADD CONSTRAINT [fk_pll_unlocker] FOREIGN KEY([unlocked_by]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[places]') AND name = N'fk_places_district')
    ALTER TABLE [dbo].[places] WITH CHECK ADD CONSTRAINT [fk_places_district] FOREIGN KEY([district_id]) REFERENCES [dbo].[districts] ([district_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[places]') AND name = N'fk_places_partner')
    ALTER TABLE [dbo].[places] WITH CHECK ADD CONSTRAINT [fk_places_partner] FOREIGN KEY([partner_id]) REFERENCES [dbo].[partner_profiles] ([partner_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[public_catalog_change_log]') AND name = N'FK__public_ca__place__6497E884')
    ALTER TABLE [dbo].[public_catalog_change_log] WITH CHECK ADD CONSTRAINT [FK__public_ca__place__6497E884] FOREIGN KEY([place_id]) REFERENCES [dbo].[places] ([place_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[public_place_provenance]') AND name = N'FK__public_pl__place__5FD33367')
    ALTER TABLE [dbo].[public_place_provenance] WITH CHECK ADD CONSTRAINT [FK__public_pl__place__5FD33367] FOREIGN KEY([place_id]) REFERENCES [dbo].[places] ([place_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[public_stay_details]') AND name = N'FK__public_st__place__72E607DB')
    ALTER TABLE [dbo].[public_stay_details] WITH CHECK ADD CONSTRAINT [FK__public_st__place__72E607DB] FOREIGN KEY([place_id]) REFERENCES [dbo].[places] ([place_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[refresh_tokens]') AND name = N'FK_refresh_tokens_users')
    ALTER TABLE [dbo].[refresh_tokens] WITH CHECK ADD CONSTRAINT [FK_refresh_tokens_users] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[restaurants]') AND name = N'fk_rest_cuisine')
    ALTER TABLE [dbo].[restaurants] WITH CHECK ADD CONSTRAINT [fk_rest_cuisine] FOREIGN KEY([cuisine_id]) REFERENCES [dbo].[cuisines] ([cuisine_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[restaurants]') AND name = N'fk_rest_place')
    ALTER TABLE [dbo].[restaurants] WITH CHECK ADD CONSTRAINT [fk_rest_place] FOREIGN KEY([place_id], [place_type]) REFERENCES [dbo].[places] ([place_id], [place_type]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[review_cooldowns]') AND name = N'fk_review_cooldowns_place')
    ALTER TABLE [dbo].[review_cooldowns] WITH CHECK ADD CONSTRAINT [fk_review_cooldowns_place] FOREIGN KEY([place_id]) REFERENCES [dbo].[places] ([place_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[review_cooldowns]') AND name = N'fk_review_cooldowns_user')
    ALTER TABLE [dbo].[review_cooldowns] WITH CHECK ADD CONSTRAINT [fk_review_cooldowns_user] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[review_images]') AND name = N'fk_review_images_review')
    ALTER TABLE [dbo].[review_images] WITH CHECK ADD CONSTRAINT [fk_review_images_review] FOREIGN KEY([review_id]) REFERENCES [dbo].[reviews] ([review_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[reviews]') AND name = N'fk_rev_moderator')
    ALTER TABLE [dbo].[reviews] WITH CHECK ADD CONSTRAINT [fk_rev_moderator] FOREIGN KEY([moderated_by]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[reviews]') AND name = N'fk_rev_place')
    ALTER TABLE [dbo].[reviews] WITH CHECK ADD CONSTRAINT [fk_rev_place] FOREIGN KEY([place_id]) REFERENCES [dbo].[places] ([place_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[reviews]') AND name = N'fk_rev_user')
    ALTER TABLE [dbo].[reviews] WITH CHECK ADD CONSTRAINT [fk_rev_user] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[room_types]') AND name = N'fk_room_acc')
    ALTER TABLE [dbo].[room_types] WITH CHECK ADD CONSTRAINT [fk_room_acc] FOREIGN KEY([place_id]) REFERENCES [dbo].[accommodations] ([place_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[route_cache]') AND name = N'fk_rc_from')
    ALTER TABLE [dbo].[route_cache] WITH CHECK ADD CONSTRAINT [fk_rc_from] FOREIGN KEY([from_place_id]) REFERENCES [dbo].[places] ([place_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[route_cache]') AND name = N'fk_rc_mode')
    ALTER TABLE [dbo].[route_cache] WITH CHECK ADD CONSTRAINT [fk_rc_mode] FOREIGN KEY([mode_id]) REFERENCES [dbo].[transport_modes] ([mode_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[route_cache]') AND name = N'fk_rc_to')
    ALTER TABLE [dbo].[route_cache] WITH CHECK ADD CONSTRAINT [fk_rc_to] FOREIGN KEY([to_place_id]) REFERENCES [dbo].[places] ([place_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[subscription_status_logs]') AND name = N'FK_sub_logs_subscription')
    ALTER TABLE [dbo].[subscription_status_logs] WITH CHECK ADD CONSTRAINT [FK_sub_logs_subscription] FOREIGN KEY([subscription_id]) REFERENCES [dbo].[partner_subscriptions] ([subscription_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[subscription_status_logs]') AND name = N'FK_sub_logs_user')
    ALTER TABLE [dbo].[subscription_status_logs] WITH CHECK ADD CONSTRAINT [FK_sub_logs_user] FOREIGN KEY([action_by_user_id]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_answer_options]') AND name = N'FK__survey_an__answe__4F9CCB9E')
    ALTER TABLE [dbo].[survey_answer_options] WITH CHECK ADD CONSTRAINT [FK__survey_an__answe__4F9CCB9E] FOREIGN KEY([answer_id]) REFERENCES [dbo].[survey_answers] ([answer_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_answer_options]') AND name = N'FK__survey_an__optio__5090EFD7')
    ALTER TABLE [dbo].[survey_answer_options] WITH CHECK ADD CONSTRAINT [FK__survey_an__optio__5090EFD7] FOREIGN KEY([option_id]) REFERENCES [dbo].[survey_question_options] ([option_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_answers]') AND name = N'fk_sa_option')
    ALTER TABLE [dbo].[survey_answers] WITH CHECK ADD CONSTRAINT [fk_sa_option] FOREIGN KEY([option_id]) REFERENCES [dbo].[survey_question_options] ([option_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_answers]') AND name = N'fk_sa_question')
    ALTER TABLE [dbo].[survey_answers] WITH CHECK ADD CONSTRAINT [fk_sa_question] FOREIGN KEY([question_id]) REFERENCES [dbo].[survey_questions] ([question_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_answers]') AND name = N'fk_sa_response')
    ALTER TABLE [dbo].[survey_answers] WITH CHECK ADD CONSTRAINT [fk_sa_response] FOREIGN KEY([response_id]) REFERENCES [dbo].[survey_responses] ([response_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_appreciation_deliveries]') AND name = N'FK__survey_ap__respo__4119A21D')
    ALTER TABLE [dbo].[survey_appreciation_deliveries] WITH CHECK ADD CONSTRAINT [FK__survey_ap__respo__4119A21D] FOREIGN KEY([response_id]) REFERENCES [dbo].[survey_responses] ([response_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_question_options]') AND name = N'fk_sqo_question')
    ALTER TABLE [dbo].[survey_question_options] WITH CHECK ADD CONSTRAINT [fk_sqo_question] FOREIGN KEY([question_id]) REFERENCES [dbo].[survey_questions] ([question_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_questions]') AND name = N'fk_sq_survey')
    ALTER TABLE [dbo].[survey_questions] WITH CHECK ADD CONSTRAINT [fk_sq_survey] FOREIGN KEY([survey_id]) REFERENCES [dbo].[surveys] ([survey_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_responses]') AND name = N'fk_sr_itin')
    ALTER TABLE [dbo].[survey_responses] WITH CHECK ADD CONSTRAINT [fk_sr_itin] FOREIGN KEY([itinerary_id]) REFERENCES [dbo].[itineraries] ([itinerary_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_responses]') AND name = N'fk_sr_place')
    ALTER TABLE [dbo].[survey_responses] WITH CHECK ADD CONSTRAINT [fk_sr_place] FOREIGN KEY([place_id]) REFERENCES [dbo].[places] ([place_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_responses]') AND name = N'fk_sr_survey')
    ALTER TABLE [dbo].[survey_responses] WITH CHECK ADD CONSTRAINT [fk_sr_survey] FOREIGN KEY([survey_id]) REFERENCES [dbo].[surveys] ([survey_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_responses]') AND name = N'fk_sr_user')
    ALTER TABLE [dbo].[survey_responses] WITH CHECK ADD CONSTRAINT [fk_sr_user] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_trip_invitations]') AND name = N'FK__survey_tr__user___47C69FAC')
    ALTER TABLE [dbo].[survey_trip_invitations] WITH CHECK ADD CONSTRAINT [FK__survey_tr__user___47C69FAC] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[surveys]') AND name = N'fk_survey_user')
    ALTER TABLE [dbo].[surveys] WITH CHECK ADD CONSTRAINT [fk_survey_user] FOREIGN KEY([created_by]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[system_settings]') AND name = N'fk_setting_user')
    ALTER TABLE [dbo].[system_settings] WITH CHECK ADD CONSTRAINT [fk_setting_user] FOREIGN KEY([updated_by]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[user_favorites]') AND name = N'fk_fav_place')
    ALTER TABLE [dbo].[user_favorites] WITH CHECK ADD CONSTRAINT [fk_fav_place] FOREIGN KEY([place_id]) REFERENCES [dbo].[places] ([place_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[user_favorites]') AND name = N'fk_fav_user')
    ALTER TABLE [dbo].[user_favorites] WITH CHECK ADD CONSTRAINT [fk_fav_user] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[user_itinerary_preferences]') AND name = N'FK__user_itin__user___269AB60B')
    ALTER TABLE [dbo].[user_itinerary_preferences] WITH CHECK ADD CONSTRAINT [FK__user_itin__user___269AB60B] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[user_memberships]') AND name = N'fk_mem_tier')
    ALTER TABLE [dbo].[user_memberships] WITH CHECK ADD CONSTRAINT [fk_mem_tier] FOREIGN KEY([tier_id]) REFERENCES [dbo].[vip_tiers] ([tier_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[user_memberships]') AND name = N'fk_mem_user')
    ALTER TABLE [dbo].[user_memberships] WITH CHECK ADD CONSTRAINT [fk_mem_user] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[user_preferences]') AND name = N'fk_pref_category')
    ALTER TABLE [dbo].[user_preferences] WITH CHECK ADD CONSTRAINT [fk_pref_category] FOREIGN KEY([preferred_category_id]) REFERENCES [dbo].[attraction_categories] ([category_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[user_preferences]') AND name = N'fk_pref_cuisine')
    ALTER TABLE [dbo].[user_preferences] WITH CHECK ADD CONSTRAINT [fk_pref_cuisine] FOREIGN KEY([preferred_cuisine_id]) REFERENCES [dbo].[cuisines] ([cuisine_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[user_preferences]') AND name = N'fk_pref_taste')
    ALTER TABLE [dbo].[user_preferences] WITH CHECK ADD CONSTRAINT [fk_pref_taste] FOREIGN KEY([preferred_taste_id]) REFERENCES [dbo].[tastes] ([taste_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[user_preferences]') AND name = N'fk_pref_user')
    ALTER TABLE [dbo].[user_preferences] WITH CHECK ADD CONSTRAINT [fk_pref_user] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[users]') AND name = N'fk_users_role')
    ALTER TABLE [dbo].[users] WITH CHECK ADD CONSTRAINT [fk_users_role] FOREIGN KEY([role_id]) REFERENCES [dbo].[roles] ([role_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[dbo].[vip_offers]') AND name = N'fk_offer_tier')
    ALTER TABLE [dbo].[vip_offers] WITH CHECK ADD CONSTRAINT [fk_offer_tier] FOREIGN KEY([min_tier_id]) REFERENCES [dbo].[vip_tiers] ([tier_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[planner].[itineraries]') AND name = N'FK__itinerari__user___00750D23')
    ALTER TABLE [planner].[itineraries] WITH CHECK ADD CONSTRAINT [FK__itinerari__user___00750D23] FOREIGN KEY([user_id]) REFERENCES [dbo].[users] ([user_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[planner].[itinerary_budgets]') AND name = N'FK__itinerary__itine__1293BD5E')
    ALTER TABLE [planner].[itinerary_budgets] WITH CHECK ADD CONSTRAINT [FK__itinerary__itine__1293BD5E] FOREIGN KEY([itinerary_id]) REFERENCES [planner].[itineraries] ([id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'[planner].[itinerary_items]') AND name = N'FK__itinerary__itine__0CDAE408')
    ALTER TABLE [planner].[itinerary_items] WITH CHECK ADD CONSTRAINT [FK__itinerary__itine__0CDAE408] FOREIGN KEY([itinerary_id]) REFERENCES [planner].[itineraries] ([id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[accommodations]') AND name = N'chk_acc_kind')
    ALTER TABLE [dbo].[accommodations] WITH CHECK ADD CONSTRAINT [chk_acc_kind] CHECK ([accommodation_type]='APARTMENT' OR [accommodation_type]='HOSTEL' OR [accommodation_type]='RESORT' OR [accommodation_type]='HOMESTAY' OR [accommodation_type]='HOTEL');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[accommodations]') AND name = N'chk_acc_star')
    ALTER TABLE [dbo].[accommodations] WITH CHECK ADD CONSTRAINT [chk_acc_star] CHECK ([star_rating] IS NULL OR [star_rating]>=(1) AND [star_rating]<=(5));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[accommodations]') AND name = N'chk_acc_type')
    ALTER TABLE [dbo].[accommodations] WITH CHECK ADD CONSTRAINT [chk_acc_type] CHECK ([place_type]='ACCOMMODATION');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[ai_user_preferences]') AND name = N'CK__ai_user_p__conse__06ED0088')
    ALTER TABLE [dbo].[ai_user_preferences] WITH CHECK ADD CONSTRAINT [CK__ai_user_p__conse__06ED0088] CHECK ([consent_source]='UI_CONFIRM' OR [consent_source]='CHAT_EXPLICIT');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[attractions]') AND name = N'chk_attr_duration')
    ALTER TABLE [dbo].[attractions] WITH CHECK ADD CONSTRAINT [chk_attr_duration] CHECK ([visit_duration_minutes] IS NULL OR [visit_duration_minutes]>(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[attractions]') AND name = N'chk_attr_price')
    ALTER TABLE [dbo].[attractions] WITH CHECK ADD CONSTRAINT [chk_attr_price] CHECK ([ticket_price]>=(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[attractions]') AND name = N'chk_attr_type')
    ALTER TABLE [dbo].[attractions] WITH CHECK ADD CONSTRAINT [chk_attr_type] CHECK ([place_type]='ATTRACTION');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[bookings]') AND name = N'CK__bookings__bookin__0E391C95')
    ALTER TABLE [dbo].[bookings] WITH CHECK ADD CONSTRAINT [CK__bookings__bookin__0E391C95] CHECK ([booking_type]='TICKET' OR [booking_type]='TABLE' OR [booking_type]='STAY');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[bookings]') AND name = N'CK__bookings__status__0F2D40CE')
    ALTER TABLE [dbo].[bookings] WITH CHECK ADD CONSTRAINT [CK__bookings__status__0F2D40CE] CHECK ([status]='COMPLETED' OR [status]='CANCELLED' OR [status]='CONFIRMED' OR [status]='PENDING');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[chat_messages]') AND name = N'chk_cm_sender')
    ALTER TABLE [dbo].[chat_messages] WITH CHECK ADD CONSTRAINT [chk_cm_sender] CHECK ([sender]='AI' OR [sender]='USER');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[event_reminders]') AND name = N'CK_event_reminders_status')
    ALTER TABLE [dbo].[event_reminders] WITH CHECK ADD CONSTRAINT [CK_event_reminders_status] CHECK ([delivery_status]='FAILED' OR [delivery_status]='DEV_LOGGED' OR [delivery_status]='SENT' OR [delivery_status]='PENDING');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[event_submissions]') AND name = N'CK_event_submissions_status')
    ALTER TABLE [dbo].[event_submissions] WITH CHECK ADD CONSTRAINT [CK_event_submissions_status] CHECK ([status]='REJECTED' OR [status]='APPROVED' OR [status]='PENDING');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[events]') AND name = N'CK_events_status')
    ALTER TABLE [dbo].[events] WITH CHECK ADD CONSTRAINT [CK_events_status] CHECK ([status]='CANCELLED' OR [status]='POSTPONED' OR [status]='RESCHEDULED' OR [status]='PUBLISHED' OR [status]='DRAFT');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[events]') AND name = N'CK_events_ticket_type')
    ALTER TABLE [dbo].[events] WITH CHECK ADD CONSTRAINT [CK_events_ticket_type] CHECK ([ticket_type]='UNANNOUNCED' OR [ticket_type]='PAID' OR [ticket_type]='FREE_REGISTRATION' OR [ticket_type]='FREE_OPEN');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itineraries]') AND name = N'chk_itin_bstatus')
    ALTER TABLE [dbo].[itineraries] WITH CHECK ADD CONSTRAINT [chk_itin_bstatus] CHECK ([budget_status] IS NULL OR ([budget_status]='OVER' OR [budget_status]='FIT'));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itineraries]') AND name = N'chk_itin_budget')
    ALTER TABLE [dbo].[itineraries] WITH CHECK ADD CONSTRAINT [chk_itin_budget] CHECK ([budget]>(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itineraries]') AND name = N'chk_itin_cost')
    ALTER TABLE [dbo].[itineraries] WITH CHECK ADD CONSTRAINT [chk_itin_cost] CHECK ([total_estimated_cost]>=(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itineraries]') AND name = N'chk_itin_days')
    ALTER TABLE [dbo].[itineraries] WITH CHECK ADD CONSTRAINT [chk_itin_days] CHECK ([num_days]>=(1) AND [num_days]<=(3));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itineraries]') AND name = N'chk_itin_people')
    ALTER TABLE [dbo].[itineraries] WITH CHECK ADD CONSTRAINT [chk_itin_people] CHECK ([num_people]>=(1));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itineraries]') AND name = N'chk_itin_status')
    ALTER TABLE [dbo].[itineraries] WITH CHECK ADD CONSTRAINT [chk_itin_status] CHECK ([status]='COMPLETED' OR [status]='CONFIRMED' OR [status]='DRAFT');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_alternatives]') AND name = N'chk_alt_saving')
    ALTER TABLE [dbo].[itinerary_alternatives] WITH CHECK ADD CONSTRAINT [chk_alt_saving] CHECK ([cost_saving] IS NULL OR [cost_saving]>=(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_alternatives]') AND name = N'chk_alt_status')
    ALTER TABLE [dbo].[itinerary_alternatives] WITH CHECK ADD CONSTRAINT [chk_alt_status] CHECK ([status]='REJECTED' OR [status]='ACCEPTED' OR [status]='SUGGESTED');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_catalog_places]') AND name = N'CK__itinerary___kind__23BE4960')
    ALTER TABLE [dbo].[itinerary_catalog_places] WITH CHECK ADD CONSTRAINT [CK__itinerary___kind__23BE4960] CHECK ([kind]=N'ENTERTAINMENT' OR [kind]=N'ATTRACTION' OR [kind]=N'FOOD' OR [kind]=N'STAY');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_catalog_places]') AND name = N'CK__itinerary__price__22CA2527')
    ALTER TABLE [dbo].[itinerary_catalog_places] WITH CHECK ADD CONSTRAINT [CK__itinerary__price__22CA2527] CHECK ([price]>=(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_catalog_preferences]') AND name = N'CK__itinerary__prefe__3AA1AEB8')
    ALTER TABLE [dbo].[itinerary_catalog_preferences] WITH CHECK ADD CONSTRAINT [CK__itinerary__prefe__3AA1AEB8] CHECK ([preference]=N'Check-in sống ảo' OR [preference]=N'Phiêu lưu mạo hiểm' OR [preference]=N'Di sản & Văn hoá' OR [preference]=N'Biển & Nghỉ dưỡng' OR [preference]=N'Ẩm thực địa phương');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_days]') AND name = N'chk_day_number')
    ALTER TABLE [dbo].[itinerary_days] WITH CHECK ADD CONSTRAINT [chk_day_number] CHECK ([day_number]>=(1) AND [day_number]<=(3));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_items]') AND name = N'chk_item_money')
    ALTER TABLE [dbo].[itinerary_items] WITH CHECK ADD CONSTRAINT [chk_item_money] CHECK ([unit_price]>=(0) AND [estimated_cost]>=(0) AND [travel_cost]>=(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_items]') AND name = N'chk_item_qty')
    ALTER TABLE [dbo].[itinerary_items] WITH CHECK ADD CONSTRAINT [chk_item_qty] CHECK ([quantity]>(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_items]') AND name = N'chk_item_ref')
    ALTER TABLE [dbo].[itinerary_items] WITH CHECK ADD CONSTRAINT [chk_item_ref] CHECK (([room_type_id] IS NULL OR [item_type]='STAY') AND ([menu_item_id] IS NULL OR [item_type]='MEAL'));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[itinerary_items]') AND name = N'chk_item_type')
    ALTER TABLE [dbo].[itinerary_items] WITH CHECK ADD CONSTRAINT [chk_item_type] CHECK ([item_type]='VISIT' OR [item_type]='MEAL' OR [item_type]='STAY');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[menu_items]') AND name = N'chk_menu_price')
    ALTER TABLE [dbo].[menu_items] WITH CHECK ADD CONSTRAINT [chk_menu_price] CHECK ([price]>=(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[opening_hours]') AND name = N'chk_open_day')
    ALTER TABLE [dbo].[opening_hours] WITH CHECK ADD CONSTRAINT [chk_open_day] CHECK ([day_of_week]>=(1) AND [day_of_week]<=(7));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_profiles]') AND name = N'chk_partner_status')
    ALTER TABLE [dbo].[partner_profiles] WITH CHECK ADD CONSTRAINT [chk_partner_status] CHECK ([approval_status]='REJECTED' OR [approval_status]='APPROVED' OR [approval_status]='PENDING');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_profiles]') AND name = N'CK_partner_profiles_service_type')
    ALTER TABLE [dbo].[partner_profiles] WITH CHECK ADD CONSTRAINT [CK_partner_profiles_service_type] CHECK ([service_type] IS NULL OR ([service_type]=N'TICKET' OR [service_type]=N'TABLE' OR [service_type]=N'STAY'));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_subscriptions]') AND name = N'CK_partner_subscriptions_pay_status')
    ALTER TABLE [dbo].[partner_subscriptions] WITH CHECK ADD CONSTRAINT [CK_partner_subscriptions_pay_status] CHECK ([payment_status]='REJECTED' OR [payment_status]='PAID' OR [payment_status]='PENDING');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_subscriptions]') AND name = N'CK_partner_subscriptions_price')
    ALTER TABLE [dbo].[partner_subscriptions] WITH CHECK ADD CONSTRAINT [CK_partner_subscriptions_price] CHECK ([price]>=(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[partner_subscriptions]') AND name = N'CK_partner_subscriptions_sub_status')
    ALTER TABLE [dbo].[partner_subscriptions] WITH CHECK ADD CONSTRAINT [CK_partner_subscriptions_sub_status] CHECK ([subscription_status]='CANCELLED' OR [subscription_status]='REJECTED' OR [subscription_status]='EXPIRED' OR [subscription_status]='ACTIVE' OR [subscription_status]='PENDING');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[payments]') AND name = N'CK__payments__method__2057CCD0')
    ALTER TABLE [dbo].[payments] WITH CHECK ADD CONSTRAINT [CK__payments__method__2057CCD0] CHECK ([method]='VNPAY' OR [method]='MOMO' OR [method]='BANK_TRANSFER' OR [method]='CASH');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[payments]') AND name = N'CK__payments__status__214BF109')
    ALTER TABLE [dbo].[payments] WITH CHECK ADD CONSTRAINT [CK__payments__status__214BF109] CHECK ([status]='REFUNDED' OR [status]='FAILED' OR [status]='PAID' OR [status]='PENDING');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[places]') AND name = N'chk_places_booking_url')
    ALTER TABLE [dbo].[places] WITH CHECK ADD CONSTRAINT [chk_places_booking_url] CHECK ([booking_url] IS NULL OR [booking_url] like 'http://%' OR [booking_url] like 'https://%');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[places]') AND name = N'chk_places_lat')
    ALTER TABLE [dbo].[places] WITH CHECK ADD CONSTRAINT [chk_places_lat] CHECK ([latitude] IS NULL OR [latitude]>=(-90) AND [latitude]<=(90));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[places]') AND name = N'chk_places_lng')
    ALTER TABLE [dbo].[places] WITH CHECK ADD CONSTRAINT [chk_places_lng] CHECK ([longitude] IS NULL OR [longitude]>=(-180) AND [longitude]<=(180));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[places]') AND name = N'chk_places_rating')
    ALTER TABLE [dbo].[places] WITH CHECK ADD CONSTRAINT [chk_places_rating] CHECK ([avg_rating]>=(0) AND [avg_rating]<=(5));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[places]') AND name = N'chk_places_status')
    ALTER TABLE [dbo].[places] WITH CHECK ADD CONSTRAINT [chk_places_status] CHECK ([status]='LOCKED' OR [status]='HIDDEN' OR [status]='ACTIVE' OR [status]='PENDING');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[places]') AND name = N'chk_places_type')
    ALTER TABLE [dbo].[places] WITH CHECK ADD CONSTRAINT [chk_places_type] CHECK ([place_type]='ATTRACTION' OR [place_type]='RESTAURANT' OR [place_type]='ACCOMMODATION');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[public_place_provenance]') AND name = N'CK__public_pl__facts__61BB7BD9')
    ALTER TABLE [dbo].[public_place_provenance] WITH CHECK ADD CONSTRAINT [CK__public_pl__facts__61BB7BD9] CHECK (isjson([facts_json])=(1));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[public_stay_details]') AND name = N'CK__public_st__facts__73DA2C14')
    ALTER TABLE [dbo].[public_stay_details] WITH CHECK ADD CONSTRAINT [CK__public_st__facts__73DA2C14] CHECK (isjson([facts_json])=(1));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[restaurants]') AND name = N'chk_rest_price')
    ALTER TABLE [dbo].[restaurants] WITH CHECK ADD CONSTRAINT [chk_rest_price] CHECK (([price_min] IS NULL OR [price_min]>=(0)) AND ([price_max] IS NULL OR [price_max]>=(0)) AND ([price_min] IS NULL OR [price_max] IS NULL OR [price_max]>=[price_min]));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[restaurants]') AND name = N'chk_rest_type')
    ALTER TABLE [dbo].[restaurants] WITH CHECK ADD CONSTRAINT [chk_rest_type] CHECK ([place_type]='RESTAURANT');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[review_images]') AND name = N'ck_review_images_mime')
    ALTER TABLE [dbo].[review_images] WITH CHECK ADD CONSTRAINT [ck_review_images_mime] CHECK ([mime_type]='image/webp' OR [mime_type]='image/png' OR [mime_type]='image/jpeg');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[review_images]') AND name = N'ck_review_images_order')
    ALTER TABLE [dbo].[review_images] WITH CHECK ADD CONSTRAINT [ck_review_images_order] CHECK ([image_order]>=(0) AND [image_order]<=(4));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[reviews]') AND name = N'chk_rev_rating')
    ALTER TABLE [dbo].[reviews] WITH CHECK ADD CONSTRAINT [chk_rev_rating] CHECK ([rating]>=(1) AND [rating]<=(5));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[reviews]') AND name = N'chk_rev_status')
    ALTER TABLE [dbo].[reviews] WITH CHECK ADD CONSTRAINT [chk_rev_status] CHECK ([status]='HIDDEN' OR [status]='APPROVED' OR [status]='PENDING');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[room_types]') AND name = N'chk_room_count')
    ALTER TABLE [dbo].[room_types] WITH CHECK ADD CONSTRAINT [chk_room_count] CHECK ([room_count]>(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[room_types]') AND name = N'chk_room_orig')
    ALTER TABLE [dbo].[room_types] WITH CHECK ADD CONSTRAINT [chk_room_orig] CHECK ([original_price] IS NULL OR [original_price]>=[price_per_night]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[room_types]') AND name = N'chk_room_price')
    ALTER TABLE [dbo].[room_types] WITH CHECK ADD CONSTRAINT [chk_room_price] CHECK ([price_per_night]>=(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[room_types]') AND name = N'chk_room_status')
    ALTER TABLE [dbo].[room_types] WITH CHECK ADD CONSTRAINT [chk_room_status] CHECK ([status]='HIDDEN' OR [status]='ACTIVE');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[route_cache]') AND name = N'chk_rc_diff')
    ALTER TABLE [dbo].[route_cache] WITH CHECK ADD CONSTRAINT [chk_rc_diff] CHECK ([from_place_id]<>[to_place_id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[route_cache]') AND name = N'chk_rc_dist')
    ALTER TABLE [dbo].[route_cache] WITH CHECK ADD CONSTRAINT [chk_rc_dist] CHECK ([distance_km] IS NULL OR [distance_km]>=(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[subscription_packages]') AND name = N'CK_subscription_packages_duration')
    ALTER TABLE [dbo].[subscription_packages] WITH CHECK ADD CONSTRAINT [CK_subscription_packages_duration] CHECK ([duration_months]>(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[subscription_packages]') AND name = N'CK_subscription_packages_price')
    ALTER TABLE [dbo].[subscription_packages] WITH CHECK ADD CONSTRAINT [CK_subscription_packages_price] CHECK ([price]>=(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_answers]') AND name = N'chk_sa_score')
    ALTER TABLE [dbo].[survey_answers] WITH CHECK ADD CONSTRAINT [chk_sa_score] CHECK ([answer_score] IS NULL OR [answer_score]>=(1) AND [answer_score]<=(5));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_appreciation_deliveries]') AND name = N'CK_survey_appreciation_status')
    ALTER TABLE [dbo].[survey_appreciation_deliveries] WITH CHECK ADD CONSTRAINT [CK_survey_appreciation_status] CHECK ([delivery_status]='DEV_LOGGED' OR [delivery_status]='FAILED' OR [delivery_status]='SKIPPED_COOLDOWN' OR [delivery_status]='SENT');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_questions]') AND name = N'chk_sq_type')
    ALTER TABLE [dbo].[survey_questions] WITH CHECK ADD CONSTRAINT [chk_sq_type] CHECK ([question_type]='CHOICE' OR [question_type]='TEXT' OR [question_type]='RATING');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_responses]') AND name = N'chk_sr_status')
    ALTER TABLE [dbo].[survey_responses] WITH CHECK ADD CONSTRAINT [chk_sr_status] CHECK ([status]='SUBMITTED' OR [status]='SENT');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[survey_trip_invitations]') AND name = N'CK_survey_trip_invitation_status')
    ALTER TABLE [dbo].[survey_trip_invitations] WITH CHECK ADD CONSTRAINT [CK_survey_trip_invitation_status] CHECK ([delivery_status]='DEV_LOGGED' OR [delivery_status]='FAILED' OR [delivery_status]='SENT');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[surveys]') AND name = N'chk_survey_status')
    ALTER TABLE [dbo].[surveys] WITH CHECK ADD CONSTRAINT [chk_survey_status] CHECK ([status]='CLOSED' OR [status]='OPEN' OR [status]='DRAFT');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[surveys]') AND name = N'chk_survey_target')
    ALTER TABLE [dbo].[surveys] WITH CHECK ADD CONSTRAINT [chk_survey_target] CHECK ([target_role]='ALL' OR [target_role]='PARTNER' OR [target_role]='USER');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[transport_modes]') AND name = N'chk_mode_cost')
    ALTER TABLE [dbo].[transport_modes] WITH CHECK ADD CONSTRAINT [chk_mode_cost] CHECK ([cost_per_km]>=(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[user_itinerary_preferences]') AND name = N'CK__user_itin__prefe__2882FE7D')
    ALTER TABLE [dbo].[user_itinerary_preferences] WITH CHECK ADD CONSTRAINT [CK__user_itin__prefe__2882FE7D] CHECK (isjson([preferences_json])=(1));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[user_memberships]') AND name = N'chk_mem_points')
    ALTER TABLE [dbo].[user_memberships] WITH CHECK ADD CONSTRAINT [chk_mem_points] CHECK ([points]>=(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[user_preferences]') AND name = N'chk_pref_budget')
    ALTER TABLE [dbo].[user_preferences] WITH CHECK ADD CONSTRAINT [chk_pref_budget] CHECK ([default_budget_per_day] IS NULL OR [default_budget_per_day]>(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[users]') AND name = N'chk_users_status')
    ALTER TABLE [dbo].[users] WITH CHECK ADD CONSTRAINT [chk_users_status] CHECK ([status]='LOCKED' OR [status]='ACTIVE');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[vip_offers]') AND name = N'chk_offer_discount')
    ALTER TABLE [dbo].[vip_offers] WITH CHECK ADD CONSTRAINT [chk_offer_discount] CHECK ([discount_percent] IS NULL OR [discount_percent]>=(0) AND [discount_percent]<=(100));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[dbo].[vip_tiers]') AND name = N'chk_tier_points')
    ALTER TABLE [dbo].[vip_tiers] WITH CHECK ADD CONSTRAINT [chk_tier_points] CHECK ([min_points]>=(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itineraries]') AND name = N'CK__itinerari__day_c__062DE679')
    ALTER TABLE [planner].[itineraries] WITH CHECK ADD CONSTRAINT [CK__itinerari__day_c__062DE679] CHECK ([day_count]>=(1) AND [day_count]<=(3));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itineraries]') AND name = N'CK__itinerari__guest__07220AB2')
    ALTER TABLE [planner].[itineraries] WITH CHECK ADD CONSTRAINT [CK__itinerari__guest__07220AB2] CHECK ([guest_count]>(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itineraries]') AND name = N'CK__itinerari__statu__0539C240')
    ALTER TABLE [planner].[itineraries] WITH CHECK ADD CONSTRAINT [CK__itinerari__statu__0539C240] CHECK ([status]=N'ARCHIVED' OR [status]=N'SAVED' OR [status]=N'DRAFT');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itineraries]') AND name = N'CK__itineraries__08162EEB')
    ALTER TABLE [planner].[itineraries] WITH CHECK ADD CONSTRAINT [CK__itineraries__08162EEB] CHECK (isjson([generation_input_json])=(1) AND isjson([notices_json])=(1) AND isjson([recommendations_json])=(1) AND isjson([needs_json])=(1));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itinerary_budgets]') AND name = N'CK__itinerary__budge__184C96B4')
    ALTER TABLE [planner].[itinerary_budgets] WITH CHECK ADD CONSTRAINT [CK__itinerary__budge__184C96B4] CHECK ([budget_status]=N'over-budget' OR [budget_status]=N'within-budget');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itinerary_budgets]') AND name = N'CK__itinerary_budget__15702A09')
    ALTER TABLE [planner].[itinerary_budgets] WITH CHECK ADD CONSTRAINT [CK__itinerary_budget__15702A09] CHECK ([budget_amount]>=(0) AND [estimated_total]>=(0) AND [accommodation_cost]>=(0) AND [food_cost]>=(0) AND [transport_cost]>=(0) AND [attractions_cost]>=(0) AND [entertainment_cost]>=(0) AND [contingency_cost]>=(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itinerary_budgets]') AND name = N'CK__itinerary_budget__16644E42')
    ALTER TABLE [planner].[itinerary_budgets] WITH CHECK ADD CONSTRAINT [CK__itinerary_budget__16644E42] CHECK ([estimated_total]=((((([accommodation_cost]+[food_cost])+[transport_cost])+[attractions_cost])+[entertainment_cost])+[contingency_cost]));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itinerary_budgets]') AND name = N'CK__itinerary_budget__1758727B')
    ALTER TABLE [planner].[itinerary_budgets] WITH CHECK ADD CONSTRAINT [CK__itinerary_budget__1758727B] CHECK ([remaining_budget]=([budget_amount]-[estimated_total]));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itinerary_items]') AND name = N'CK__itinerary__day_n__0DCF0841')
    ALTER TABLE [planner].[itinerary_items] WITH CHECK ADD CONSTRAINT [CK__itinerary__day_n__0DCF0841] CHECK ([day_number]>=(1) AND [day_number]<=(3));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itinerary_items]') AND name = N'CK__itinerary__item___0FB750B3')
    ALTER TABLE [planner].[itinerary_items] WITH CHECK ADD CONSTRAINT [CK__itinerary__item___0FB750B3] CHECK ([item_type]=N'entertainment' OR [item_type]=N'transport' OR [item_type]=N'hotel' OR [item_type]=N'food' OR [item_type]=N'attraction');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itinerary_items]') AND name = N'CK__itinerary_items__0EC32C7A')
    ALTER TABLE [planner].[itinerary_items] WITH CHECK ADD CONSTRAINT [CK__itinerary_items__0EC32C7A] CHECK ([estimated_cost]>=(0) AND [unit_price]>=(0) AND [quantity]>(0));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'[planner].[itinerary_training_data]') AND name = N'CK__itinerary_traini__1C1D2798')
    ALTER TABLE [planner].[itinerary_training_data] WITH CHECK ADD CONSTRAINT [CK__itinerary_traini__1C1D2798] CHECK (isjson([input_json])=(1) AND isjson([output_json])=(1));
GO

USE [master]
GO
ALTER DATABASE [DaNangGo] SET READ_WRITE
GO