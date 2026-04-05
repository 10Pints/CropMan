SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[StateTransitionLog](
	[state_transition_log_id] [bigint] IDENTITY(1,1) NOT NULL,
	[object_type_code] [varchar](30) NOT NULL,
	[record_id] [int] NOT NULL,
	[state_transition_id] [int] NOT NULL,
	[from_state_id] [int] NOT NULL,
	[to_state_id] [int] NOT NULL,
	[triggered_by_user_id] [int] NULL,
	[triggered_at] [datetime] NOT NULL,
	[trigger_source_code] [varchar](20) NOT NULL,
	[notes] [nvarchar](500) NULL,
	[created_at] [datetime] NOT NULL,
	[updated_at] [datetime] NOT NULL,
	[created_by] [int] NULL,
	[updated_by] [int] NULL,
	[deleted_at] [datetime] NULL,
	[deleted_by] [int] NULL,
 CONSTRAINT [PK_StateTransitionLog] PRIMARY KEY CLUSTERED 
(
	[state_transition_log_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
CREATE NONCLUSTERED INDEX [IX_STL_object] ON [dbo].[StateTransitionLog]
(
	[object_type_code] ASC,
	[record_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[StateTransitionLog] ADD  CONSTRAINT [DF_STL_ts]  DEFAULT (getutcdate()) FOR [triggered_at]
GO
ALTER TABLE [dbo].[StateTransitionLog] ADD  CONSTRAINT [DF_StateTransitionLog_created_at]  DEFAULT (getdate()) FOR [created_at]
GO
ALTER TABLE [dbo].[StateTransitionLog] ADD  CONSTRAINT [DF_StateTransitionLog_updated_at]  DEFAULT (getdate()) FOR [updated_at]
GO
ALTER TABLE [dbo].[StateTransitionLog]  WITH CHECK ADD  CONSTRAINT [FK_STL_FromState] FOREIGN KEY([from_state_id])
REFERENCES [dbo].[State] ([state_id])
GO
ALTER TABLE [dbo].[StateTransitionLog] CHECK CONSTRAINT [FK_STL_FromState]
GO
ALTER TABLE [dbo].[StateTransitionLog]  WITH CHECK ADD  CONSTRAINT [FK_STL_ToState] FOREIGN KEY([to_state_id])
REFERENCES [dbo].[State] ([state_id])
GO
ALTER TABLE [dbo].[StateTransitionLog] CHECK CONSTRAINT [FK_STL_ToState]
GO
ALTER TABLE [dbo].[StateTransitionLog]  WITH CHECK ADD  CONSTRAINT [FK_STL_Transition] FOREIGN KEY([state_transition_id])
REFERENCES [dbo].[StateTransition] ([state_transition_id])
GO
ALTER TABLE [dbo].[StateTransitionLog] CHECK CONSTRAINT [FK_STL_Transition]
GO
