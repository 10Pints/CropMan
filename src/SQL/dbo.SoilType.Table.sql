SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[SoilType](
	[soil_type_id] [int] IDENTITY(1,1) NOT NULL,
	[soil_type_code] [varchar](30) NOT NULL,
	[description_key] [varchar](100) NOT NULL,
	[created_at] [datetime] NOT NULL,
	[updated_at] [datetime] NOT NULL,
	[created_by] [int] NULL,
	[updated_by] [int] NULL,
	[deleted_at] [datetime] NULL,
	[deleted_by] [int] NULL,
 CONSTRAINT [PK_SoilType] PRIMARY KEY CLUSTERED 
(
	[soil_type_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_SoilType_code] UNIQUE NONCLUSTERED 
(
	[soil_type_code] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[SoilType] ADD  CONSTRAINT [DF_SoilType_created_at]  DEFAULT (getdate()) FOR [created_at]
GO
ALTER TABLE [dbo].[SoilType] ADD  CONSTRAINT [DF_SoilType_updated_at]  DEFAULT (getdate()) FOR [updated_at]
GO
