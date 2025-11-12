WITH MergedTables AS (
	SELECT 
		CONVERT(char(10),[DateTime],126) AS 'Date'
		,[SkillTargetID] AS 'Agent Id'
		,SUM(LoggedOnTime) AS 'Logged On Time'
		,SUM(NotReadyTime) AS 'Not Ready Time'
		,'Timer' AS 'Channel'
		,NULL AS 'Ring Time'
		,NULL AS 'Hold Time'
		,NULL AS 'Talk Time'
		,NULL AS 'After Call Work'
	FROM t_Agent_Interval
	WHERE ([DateTime] > '2025-10-27 00:00:00.000' AND [DateTime] < '2025-10-31 23:59:59.999') 
		AND [SkillTargetID] IN (5217)
	GROUP BY CONVERT(char(10),[DateTime],126), SkillTargetID
UNION ALL
	SELECT
		CONVERT(char(10),TCD.DateTime,126) AS 'Date'
		,[AgentSkillTargetID] AS 'Agent Id'
		,NULL AS 'Logged On Time'
		,NULL AS 'Not Ready Time'
		,CASE 
			WHEN PeripheralCallType = 9
				THEN 'Outbound'
			WHEN PeripheralCallType = 41
				THEN 'Callback'
			WHEN PeripheralCallType = 2 AND SG.PeripheralName LIKE 'oc_%'
				THEN 'Outbound Campaign'
			ELSE 'Inbound'
		END AS 'Channel'
		,[RingTime] AS 'Ring Time'
		,[HoldTime] AS 'Hold Time'
		,[TalkTime] AS 'Talk Time'
		,[WorkTime] AS 'After Call Work'
	FROM [dbo].[t_Termination_Call_Detail] TCD
		LEFT JOIN [prod_awdb].[dbo].[t_Skill_Group] SG ON TCD.SkillGroupSkillTargetID = SG.SkillTargetID
	WHERE 
		(
		([DateTime] > '2025-10-27 00:00:00.000' AND [DateTime] < '2025-10-31 23:59:59.999')
		AND AgentSkillTargetID IN (5217)
		)
		AND (
		PeripheralCallType IN (2, 41)
		OR
		(PeripheralCallType IN (9)
		AND RouterCallKey = 0
		AND TalkTime > 0
		AND ([DigitsDialed] NOT LIKE '+10000%'
		AND [DigitsDialed] NOT LIKE '+1614355%'
		AND [DigitsDialed] NOT LIKE '+1614722%')))
)
SELECT
	[Date]
	,[Agent Id]
	,[LastName] + ', ' + [FirstName] AS 'Agent Name'
	,CASE 
		WHEN ISNULL(SUM(CASE WHEN Channel = 'Timer' THEN [Logged On Time] END), 0) = 0 
		THEN 0
		ELSE
			(ISNULL(SUM(CASE WHEN Channel = 'Inbound' THEN [Ring Time] + [Hold Time] + [Talk Time] END), 0)
				+ ISNULL(SUM(CASE WHEN Channel = 'Callback' THEN [Ring Time] + [Hold Time] + [Talk Time] END), 0)
				+ ISNULL(SUM(CASE WHEN Channel = 'Outbound Campaign' THEN [Ring Time] + [Hold Time] + [Talk Time] END), 0)
				+ ISNULL(SUM(CASE WHEN Channel = 'Timer' THEN [Not Ready Time] END), 0)
				* 1.0)
				/ SUM(CASE WHEN Channel = 'Timer' THEN [Logged On Time] END)
	END AS 'Occupancy'
	,CASE 
		WHEN ISNULL(SUM(CASE WHEN Channel = 'Timer' THEN [Logged On Time] END), 0) = 0 
		THEN 0
		ELSE
			(ISNULL(SUM(CASE WHEN Channel = 'Inbound' THEN [Ring Time] + [Hold Time] + [Talk Time] + [After Call Work] END), 0)
				+ ISNULL(SUM(CASE WHEN Channel = 'Callback' THEN [Ring Time] + [Hold Time] + [Talk Time] + [After Call Work] END), 0)
				+ ISNULL(SUM(CASE WHEN Channel = 'Outbound Campaign' THEN [Ring Time] + [Hold Time] + [Talk Time] + [After Call Work] END), 0)
				+ ISNULL(SUM(CASE WHEN Channel = 'Timer' THEN [Not Ready Time] END), 0)
				* 1.0)
				/ SUM(CASE WHEN Channel = 'Timer' THEN [Logged On Time] END)
	END AS 'Occupancy w/ ACW'	
	,SUM(CASE WHEN Channel = 'Timer' THEN [Logged On Time] END) AS 'LogOnTime'
	,SUM(CASE WHEN Channel = 'Timer' THEN [Not Ready Time] END) AS 'NotReadyTime'
	,COUNT(CASE WHEN Channel = 'Outbound' THEN [Channel] END) AS 'Outbound_Handled'
	,SUM(CASE WHEN Channel = 'Outbound' THEN [Ring Time] + [Hold Time] + [Talk Time] END) AS 'Outbound_HandleTime'
	,SUM(CASE WHEN Channel = 'Outbound' THEN [Ring Time] + [Hold Time] + [Talk Time] + [After Call Work] END) AS 'Outbound_HandleTimeW_ACW'
		,COUNT(CASE WHEN Channel = 'Inbound' THEN [Channel] END)
		+ COUNT(CASE WHEN Channel = 'Callback' THEN [Channel] END)
		+ COUNT(CASE WHEN Channel = 'Outbound Campaign' THEN [Channel] END) 
		AS 'ACD_Handled'
	,ISNULL(SUM(CASE WHEN Channel = 'Inbound' THEN [Ring Time] + [Hold Time] + [Talk Time] END), 0)
		+ ISNULL(SUM(CASE WHEN Channel = 'Callback' THEN [Ring Time] + [Hold Time] + [Talk Time] END), 0)
		+ ISNULL(SUM(CASE WHEN Channel = 'Outbound Campaign' THEN [Ring Time] + [Hold Time] + [Talk Time] END), 0)
		AS 'ACD_HandleTime'
	,ISNULL(SUM(CASE WHEN Channel = 'Inbound' THEN [Ring Time] + [Hold Time] + [Talk Time] + [After Call Work] END), 0)
		+ ISNULL(SUM(CASE WHEN Channel = 'Callback' THEN [Ring Time] + [Hold Time] + [Talk Time] + [After Call Work] END), 0)
		+ ISNULL(SUM(CASE WHEN Channel = 'Outbound Campaign' THEN [Ring Time] + [Hold Time] + [Talk Time] + [After Call Work] END), 0)
		AS 'ACD_HandleTimeW_ACW'
	,COUNT(CASE WHEN Channel = 'Inbound' THEN [Channel] END) AS 'Inbound_Handled'
	,SUM(CASE WHEN Channel = 'Inbound' THEN [Ring Time] + [Hold Time] + [Talk Time] END) AS 'Inbound_HandleTime'
	,SUM(CASE WHEN Channel = 'Inbound' THEN [Ring Time] + [Hold Time] + [Talk Time] + [After Call Work] END) AS 'Inbound_HandleTimeW_ACW'
	,COUNT(CASE WHEN Channel = 'Callback' THEN [Channel] END) AS 'Callback_Handled'
	,SUM(CASE WHEN Channel = 'Callback' THEN [Ring Time] + [Hold Time] + [Talk Time] END) AS 'Callback_HandleTime'
	,SUM(CASE WHEN Channel = 'Callback' THEN [Ring Time] + [Hold Time] + [Talk Time] + [After Call Work] END) AS 'Callback_HandleTimeW_ACW'
	,COUNT(CASE WHEN Channel = 'Outbound Campaign' THEN [Channel] END) AS 'OC_Handled'
	,SUM(CASE WHEN Channel = 'Outbound Campaign' THEN [Ring Time] + [Hold Time] + [Talk Time] END) AS 'OC_HandleTime'
	,SUM(CASE WHEN Channel = 'Outbound Campaign' THEN [Ring Time] + [Hold Time] + [Talk Time] + [After Call Work] END) AS 'OC_HandleTimeW_ACW'
FROM MergedTables MT
	LEFT JOIN [prod_awdb].[dbo].[t_Agent] AGT ON MT.[Agent Id] = AGT.SkillTargetID
	LEFT JOIN [prod_awdb].[dbo].[t_Person] PER on AGT.PersonID = PER.PersonID
GROUP BY [Date], [Agent Id], [LastName] + ', ' + [FirstName]

