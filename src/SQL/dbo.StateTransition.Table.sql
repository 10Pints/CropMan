SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[StateTransition](
	[state_transition_id] [int] IDENTITY(1,1) NOT NULL,
	[object_type_code] [varchar](30) NOT NULL,
	[from_state_id] [int] NOT NULL,
	[to_state_id] [int] NOT NULL,
	[required_role_id] [int] NULL,
	[operation_name] [varchar](100) NOT NULL,
	[can_be_automated] [bit] NOT NULL,
	[created_at] [datetime] NOT NULL,
	[updated_at] [datetime] NOT NULL,
	[created_by] [int] NULL,
	[updated_by] [int] NULL,
	[deleted_at] [datetime] NULL,
	[deleted_by] [int] NULL,
 CONSTRAINT [PK_StateTransition] PRIMARY KEY CLUSTERED 
(
	[state_transition_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[StateTransition] ADD  CONSTRAINT [DF_ST_auto]  DEFAULT ((0)) FOR [can_be_automated]
GO
ALTER TABLE [dbo].[StateTransition] ADD  CONSTRAINT [DF_StateTransition_created_at]  DEFAULT (getdate()) FOR [created_at]
GO
ALTER TABLE [dbo].[StateTransition] ADD  CONSTRAINT [DF_StateTransition_updated_at]  DEFAULT (getdate()) FOR [updated_at]
GO
ALTER TABLE [dbo].[StateTransition]  WITH CHECK ADD  CONSTRAINT [FK_ST_FromState] FOREIGN KEY([from_state_id])
REFERENCES [dbo].[State] ([state_id])
GO
ALTER TABLE [dbo].[StateTransition] CHECK CONSTRAINT [FK_ST_FromState]
GO
ALTER TABLE [dbo].[StateTransition]  WITH CHECK ADD  CONSTRAINT [FK_ST_Role] FOREIGN KEY([required_role_id])
REFERENCES [dbo].[Role] ([role_id])
GO
ALTER TABLE [dbo].[StateTransition] CHECK CONSTRAINT [FK_ST_Role]
GO
ALTER TABLE [dbo].[StateTransition]  WITH CHECK ADD  CONSTRAINT [FK_ST_ToState] FOREIGN KEY([to_state_id])
REFERENCES [dbo].[State] ([state_id])
GO
ALTER TABLE [dbo].[StateTransition] CHECK CONSTRAINT [FK_ST_ToState]
GO
