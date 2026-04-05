SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RoleAction](
	[role_action_id] [int] IDENTITY(1,1) NOT NULL,
	[role_id] [int] NOT NULL,
	[action_id] [int] NOT NULL,
	[creation] [int] NOT NULL,
	[created_at] [datetime] NOT NULL,
	[updated_at] [datetime] NOT NULL,
	[created_by] [int] NULL,
	[updated_by] [int] NULL,
	[deleted_at] [datetime] NULL,
	[deleted_by] [int] NULL,
 CONSTRAINT [PK_RoleAction] PRIMARY KEY CLUSTERED 
(
	[role_action_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_RoleAction] UNIQUE NONCLUSTERED 
(
	[role_id] ASC,
	[action_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[RoleAction] ADD  CONSTRAINT [DF_RoleAction_created_at]  DEFAULT (getdate()) FOR [created_at]
GO
ALTER TABLE [dbo].[RoleAction] ADD  CONSTRAINT [DF_RoleAction_updated_at]  DEFAULT (getdate()) FOR [updated_at]
GO
ALTER TABLE [dbo].[RoleAction]  WITH CHECK ADD  CONSTRAINT [FK_RoleAction_Action] FOREIGN KEY([action_id])
REFERENCES [dbo].[Action] ([action_id])
GO
ALTER TABLE [dbo].[RoleAction] CHECK CONSTRAINT [FK_RoleAction_Action]
GO
ALTER TABLE [dbo].[RoleAction]  WITH CHECK ADD  CONSTRAINT [FK_RoleAction_Role] FOREIGN KEY([role_id])
REFERENCES [dbo].[Role] ([role_id])
GO
ALTER TABLE [dbo].[RoleAction] CHECK CONSTRAINT [FK_RoleAction_Role]
GO
