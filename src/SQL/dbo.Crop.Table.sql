SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Crop](
	[crop_id] [int] IDENTITY(1,1) NOT NULL,
	[common_name_key] [varchar](100) NOT NULL,
	[scientific_name] [nvarchar](200) NULL,
	[crop_category_code] [varchar](30) NOT NULL,
	[typical_growth_days] [int] NULL,
	[agronomic_notes_key] [varchar](100) NULL,
	[created_at] [datetime] NOT NULL,
	[updated_at] [datetime] NOT NULL,
	[created_by] [int] NULL,
	[updated_by] [int] NULL,
	[deleted_at] [datetime] NULL,
	[deleted_by] [int] NULL,
 CONSTRAINT [PK_Crop] PRIMARY KEY CLUSTERED 
(
	[crop_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Crop] ADD  CONSTRAINT [DF_Crop_created_at]  DEFAULT (getdate()) FOR [created_at]
GO
ALTER TABLE [dbo].[Crop] ADD  CONSTRAINT [DF_Crop_updated_at]  DEFAULT (getdate()) FOR [updated_at]
GO
ALTER TABLE [dbo].[Crop]  WITH CHECK ADD  CONSTRAINT [CK_Crop_category] CHECK  (([crop_category_code]='Other' OR [crop_category_code]='Cereal' OR [crop_category_code]='Legume' OR [crop_category_code]='RootCrop' OR [crop_category_code]='Vegetable' OR [crop_category_code]='Fruit'))
GO
ALTER TABLE [dbo].[Crop] CHECK CONSTRAINT [CK_Crop_category]
GO
