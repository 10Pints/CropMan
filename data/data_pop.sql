INSERT INTO [dbo].[ContactDetailType]
           ([contact_detail_type_id]
           ,[contact_detail_type_name])
     VALUES
            (1, 'mobile')
		   ,(2, 'email')
		   ,(3, 'WhatsApp')
		   ,(4, 'FaceBook')
		   ,(5, 'Viber')
		   ,(6, 'Telegram')


INSERT INTO dbo.[User](user_id, username, email)
VALUES();
GO
-- Seed data: Phase 1 configuration defaults
INSERT INTO dbo.SystemConfig (config_key, config_value, creation)
VALUES
     ('JobGenerationLeadDays',           '7',    1, 1, 1)
    ,('IrrigationDeficitThresholdMm',    '20',   1, 1, 1)
    ,('DefaultRainfallEffectivenessPct', '80',   1, 1, 1)
    ,('QualityGradeScale',               '1-5',  1, 1, 1)
    ,('QualityGrade5Label',              'Reject',   1, 1, 1)
;
GO
