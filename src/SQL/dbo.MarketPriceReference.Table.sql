SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MarketPriceReference](
	[market_price_id] [int] IDENTITY(1,1) NOT NULL,
	[crop_id] [int] NOT NULL,
	[price_per_kg_php] [decimal](10, 2) NOT NULL,
	[effective_from] [date] NOT NULL,
	[effective_to] [date] NULL,
	[notes] [nvarchar](200) NULL,
	[created_at] [datetime] NOT NULL,
	[updated_at] [datetime] NOT NULL,
	[created_by] [int] NULL,
	[updated_by] [int] NULL,
	[deleted_at] [datetime] NULL,
	[deleted_by] [int] NULL,
 CONSTRAINT [PK_MarketPriceReference] PRIMARY KEY CLUSTERED 
(
	[market_price_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[MarketPriceReference] ADD  CONSTRAINT [DF_MarketPriceReference_created_at]  DEFAULT (getdate()) FOR [created_at]
GO
ALTER TABLE [dbo].[MarketPriceReference] ADD  CONSTRAINT [DF_MarketPriceReference_updated_at]  DEFAULT (getdate()) FOR [updated_at]
GO
ALTER TABLE [dbo].[MarketPriceReference]  WITH CHECK ADD  CONSTRAINT [FK_MPR_Crop] FOREIGN KEY([crop_id])
REFERENCES [dbo].[Crop] ([crop_id])
GO
ALTER TABLE [dbo].[MarketPriceReference] CHECK CONSTRAINT [FK_MPR_Crop]
GO
