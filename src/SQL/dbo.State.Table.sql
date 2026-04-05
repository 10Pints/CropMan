SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[State](
	[state_id] [int] IDENTITY(1,1) NOT NULL,
	[object_type_code] [varchar](30) NOT NULL,
	[state_code] [varchar](30) NOT NULL,
	[state_name_key] [varchar](100) NOT NULL,
	[is_terminal] [bit] NOT NULL,
	[created_at] [datetime] NOT NULL,
	[updated_at] [datetime] NOT NULL,
	[created_by] [int] NULL,
	[updated_by] [int] NULL,
	[deleted_at] [datetime] NULL,
	[deleted_by] [int] NULL,
 CONSTRAINT [PK_State] PRIMARY KEY CLUSTERED 
(
	[state_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_State] UNIQUE NONCLUSTERED 
(
	[object_type_code] ASC,
	[state_code] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[State] ADD  CONSTRAINT [DF_State_terminal]  DEFAULT ((0)) FOR [is_terminal]
GO
ALTER TABLE [dbo].[State] ADD  CONSTRAINT [DF_State_created_at]  DEFAULT (getdate()) FOR [created_at]
GO
ALTER TABLE [dbo].[State] ADD  CONSTRAINT [DF_State_updated_at]  DEFAULT (getdate()) FOR [updated_at]
GO
