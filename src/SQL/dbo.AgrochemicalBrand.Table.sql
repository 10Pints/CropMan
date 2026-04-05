SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[AgrochemicalBrand](
	[brand_id] [int] IDENTITY(1,1) NOT NULL,
	[ingredient_id] [int] NOT NULL,
	[brand_name] [nvarchar](200) NOT NULL,
	[manufacturer] [nvarchar](200) NULL,
	[formulation_type] [nvarchar](100) NULL,
	[created_at] [datetime] NOT NULL,
	[updated_at] [datetime] NOT NULL,
	[created_by] [int] NULL,
	[updated_by] [int] NULL,
	[deleted_at] [datetime] NULL,
	[deleted_by] [int] NULL,
 CONSTRAINT [PK_AgrochemicalBrand] PRIMARY KEY CLUSTERED 
(
	[brand_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[AgrochemicalBrand] ADD  CONSTRAINT [DF_AgrochemicalBrand_created_at]  DEFAULT (getdate()) FOR [created_at]
GO
ALTER TABLE [dbo].[AgrochemicalBrand] ADD  CONSTRAINT [DF_AgrochemicalBrand_updated_at]  DEFAULT (getdate()) FOR [updated_at]
GO
ALTER TABLE [dbo].[AgrochemicalBrand]  WITH CHECK ADD  CONSTRAINT [FK_AB_Ingredient] FOREIGN KEY([ingredient_id])
REFERENCES [dbo].[AgrochemicalIngredient] ([ingredient_id])
GO
ALTER TABLE [dbo].[AgrochemicalBrand] CHECK CONSTRAINT [FK_AB_Ingredient]
GO
