SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Contact](
	[contact_id] [int] IDENTITY(1,1) NOT NULL,
	[contact_type] [varchar](20) NOT NULL,
	[display_name] [nvarchar](255) NOT NULL,
	[tax_id] [nvarchar](50) NULL,
	[status] [varchar](20) NOT NULL,
	[notes] [nvarchar](max) NULL,
	[created_at] [datetime] NOT NULL,
	[updated_at] [datetime] NOT NULL,
	[created_by] [int] NOT NULL,
	[updated_by] [int] NOT NULL,
	[preferred_language_id] [int] NOT NULL,
	[deleted_at] [datetime] NULL,
	[deleted_by] [int] NULL,
 CONSTRAINT [PK__Contact__024E7A86A014EFA5] PRIMARY KEY CLUSTERED 
(
	[contact_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[Contact] ADD  CONSTRAINT [DF__Contact__status__4183B671]  DEFAULT ('active') FOR [status]
GO
ALTER TABLE [dbo].[Contact] ADD  CONSTRAINT [DF__Contact__created__436BFEE3]  DEFAULT (getdate()) FOR [created_at]
GO
ALTER TABLE [dbo].[Contact] ADD  CONSTRAINT [DF__Contact__updated__4460231C]  DEFAULT (getdate()) FOR [updated_at]
GO
ALTER TABLE [dbo].[Contact]  WITH CHECK ADD  CONSTRAINT [FK_Contact_Language] FOREIGN KEY([preferred_language_id])
REFERENCES [dbo].[Language] ([language_id])
GO
ALTER TABLE [dbo].[Contact] CHECK CONSTRAINT [FK_Contact_Language]
GO
ALTER TABLE [dbo].[Contact]  WITH CHECK ADD  CONSTRAINT [CK__Contact__contact__408F9238] CHECK  (([contact_type]='organization' OR [contact_type]='person'))
GO
ALTER TABLE [dbo].[Contact] CHECK CONSTRAINT [CK__Contact__contact__408F9238]
GO
ALTER TABLE [dbo].[Contact]  WITH CHECK ADD  CONSTRAINT [CK__Contact__status__4277DAAA] CHECK  (([status]='pending' OR [status]='inactive' OR [status]='active'))
GO
ALTER TABLE [dbo].[Contact] CHECK CONSTRAINT [CK__Contact__status__4277DAAA]
GO
