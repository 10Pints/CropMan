SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[AgrochemicalIngredient](
	[ingredient_id] [int] IDENTITY(1,1) NOT NULL,
	[ingredient_name] [nvarchar](200) NOT NULL,
	[mode_of_action] [nvarchar](200) NULL,
	[mode_of_action_code] [varchar](30) NULL,
	[resistance_threshold] [tinyint] NULL,
	[data_source] [nvarchar](200) NOT NULL,
	[data_version_date] [date] NOT NULL,
	[last_reviewed_date] [date] NULL,
	[has_data_gaps] [bit] NOT NULL,
	[data_gap_notes] [nvarchar](500) NULL,
	[creation] [int] NOT NULL,
	[created_at] [datetime] NOT NULL,
	[updated_at] [datetime] NOT NULL,
	[created_by] [int] NULL,
	[updated_by] [int] NULL,
	[deleted_at] [datetime] NULL,
	[deleted_by] [int] NULL,
 CONSTRAINT [PK_AgrochemicalIngredient] PRIMARY KEY CLUSTERED 
(
	[ingredient_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[AgrochemicalIngredient] ADD  CONSTRAINT [DF_AI_gaps]  DEFAULT ((0)) FOR [has_data_gaps]
GO
ALTER TABLE [dbo].[AgrochemicalIngredient] ADD  CONSTRAINT [DF_AgrochemicalIngredient_created_at]  DEFAULT (getdate()) FOR [created_at]
GO
ALTER TABLE [dbo].[AgrochemicalIngredient] ADD  CONSTRAINT [DF_AgrochemicalIngredient_updated_at]  DEFAULT (getdate()) FOR [updated_at]
GO
