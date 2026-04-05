SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[InputPriceList](
	[input_price_id] [int] IDENTITY(1,1) NOT NULL,
	[input_type_code] [varchar](30) NOT NULL,
	[input_name_key] [varchar](100) NOT NULL,
	[unit_code] [varchar](20) NOT NULL,
	[unit_price_php] [decimal](10, 2) NOT NULL,
	[effective_from] [date] NOT NULL,
	[effective_to] [date] NULL,
	[created_at] [datetime] NOT NULL,
	[updated_at] [datetime] NOT NULL,
	[created_by] [int] NULL,
	[updated_by] [int] NULL,
	[deleted_at] [datetime] NULL,
	[deleted_by] [int] NULL,
 CONSTRAINT [PK_InputPriceList] PRIMARY KEY CLUSTERED 
(
	[input_price_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[InputPriceList] ADD  CONSTRAINT [DF_InputPriceList_created_at]  DEFAULT (getdate()) FOR [created_at]
GO
ALTER TABLE [dbo].[InputPriceList] ADD  CONSTRAINT [DF_InputPriceList_updated_at]  DEFAULT (getdate()) FOR [updated_at]
GO
