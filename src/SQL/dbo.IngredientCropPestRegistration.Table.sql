SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[IngredientCropPestRegistration](
	[registration_id] [int] IDENTITY(1,1) NOT NULL,
	[ingredient_id] [int] NOT NULL,
	[crop_id] [int] NOT NULL,
	[pest_or_disease_name] [nvarchar](200) NOT NULL,
	[application_rate_min] [decimal](10, 4) NULL,
	[application_rate_max] [decimal](10, 4) NULL,
	[application_rate_unit] [varchar](20) NULL,
	[application_method] [nvarchar](200) NULL,
	[phi_days] [int] NULL,
	[rei_hours] [int] NULL,
	[created_at] [datetime] NOT NULL,
	[updated_at] [datetime] NOT NULL,
	[created_by] [int] NULL,
	[updated_by] [int] NULL,
	[deleted_at] [datetime] NULL,
	[deleted_by] [int] NULL,
 CONSTRAINT [PK_IngredientCropPestRegistration] PRIMARY KEY CLUSTERED 
(
	[registration_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[IngredientCropPestRegistration] ADD  CONSTRAINT [DF_IngredientCropPestRegistration_created_at]  DEFAULT (getdate()) FOR [created_at]
GO
ALTER TABLE [dbo].[IngredientCropPestRegistration] ADD  CONSTRAINT [DF_IngredientCropPestRegistration_updated_at]  DEFAULT (getdate()) FOR [updated_at]
GO
ALTER TABLE [dbo].[IngredientCropPestRegistration]  WITH CHECK ADD  CONSTRAINT [FK_ICPR_Crop] FOREIGN KEY([crop_id])
REFERENCES [dbo].[Crop] ([crop_id])
GO
ALTER TABLE [dbo].[IngredientCropPestRegistration] CHECK CONSTRAINT [FK_ICPR_Crop]
GO
ALTER TABLE [dbo].[IngredientCropPestRegistration]  WITH CHECK ADD  CONSTRAINT [FK_ICPR_Ingredient] FOREIGN KEY([ingredient_id])
REFERENCES [dbo].[AgrochemicalIngredient] ([ingredient_id])
GO
ALTER TABLE [dbo].[IngredientCropPestRegistration] CHECK CONSTRAINT [FK_ICPR_Ingredient]
GO
