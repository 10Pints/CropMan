SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LocalisedText](
	[localised_text_id] [int] IDENTITY(1,1) NOT NULL,
	[concept_key] [varchar](100) NOT NULL,
	[language_code] [char](10) NOT NULL,
	[text_value] [nvarchar](1000) NOT NULL,
	[created_at] [datetime] NOT NULL,
	[updated_at] [datetime] NOT NULL,
	[created_by] [int] NULL,
	[updated_by] [int] NULL,
	[deleted_at] [datetime] NULL,
	[deleted_by] [int] NULL,
 CONSTRAINT [PK_LocalisedText] PRIMARY KEY CLUSTERED 
(
	[localised_text_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_LocalisedText] UNIQUE NONCLUSTERED 
(
	[concept_key] ASC,
	[language_code] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
CREATE NONCLUSTERED INDEX [IX_LocalisedText_concept] ON [dbo].[LocalisedText]
(
	[concept_key] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[LocalisedText] ADD  CONSTRAINT [DF_LocalisedText_created_at]  DEFAULT (getdate()) FOR [created_at]
GO
ALTER TABLE [dbo].[LocalisedText] ADD  CONSTRAINT [DF_LocalisedText_updated_at]  DEFAULT (getdate()) FOR [updated_at]
GO
