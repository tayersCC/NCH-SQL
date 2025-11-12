SELECT
    MT.[DailyDate]
    ,MT.[Agent Id]
    ,PER.[LastName] + ', ' + PER.[FirstName] AS [Agent Name]
    ,CASE 
        WHEN ISNULL(SUM(CASE WHEN MT.Channel = 'Timer' THEN MT.[Logged On Time] END), 0) = 0 THEN 0
        ELSE
            ( ISNULL(SUM(CASE WHEN MT.Channel = 'Inbound' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] END),0)
              + ISNULL(SUM(CASE WHEN MT.Channel = 'Callback' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] END),0)
              + ISNULL(SUM(CASE WHEN MT.Channel = 'Outbound Campaign' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] END),0)
              + ISNULL(SUM(CASE WHEN MT.Channel = 'Timer' THEN MT.[Not Ready Time] END),0) * 1.0
            ) / NULLIF(SUM(CASE WHEN MT.Channel = 'Timer' THEN MT.[Logged On Time] END),0)
    END AS [Occupancy]
    ,CASE 
        WHEN ISNULL(SUM(CASE WHEN MT.Channel = 'Timer' THEN MT.[Logged On Time] END), 0) = 0 THEN 0
        ELSE
            ( ISNULL(SUM(CASE WHEN MT.Channel = 'Inbound' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] + MT.[After Call Work] END),0)
              + ISNULL(SUM(CASE WHEN MT.Channel = 'Callback' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] + MT.[After Call Work] END),0)
              + ISNULL(SUM(CASE WHEN MT.Channel = 'Outbound Campaign' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] + MT.[After Call Work] END),0)
              + ISNULL(SUM(CASE WHEN MT.Channel = 'Timer' THEN MT.[Not Ready Time] END),0) * 1.0
            ) / NULLIF(SUM(CASE WHEN MT.Channel = 'Timer' THEN MT.[Logged On Time] END),0)
    END AS [Occupancy w/ ACW]
    ,ISNULL(SUM(CASE WHEN MT.Channel = 'Timer' THEN MT.[Logged On Time] END), 0) AS [LoggedOnTime]
    ,ISNULL(SUM(CASE WHEN MT.Channel = 'Timer' THEN MT.[Not Ready Time] END), 0)  AS [NotReadyTime]
    ,ISNULL(COUNT(CASE WHEN MT.Channel = 'Outbound' THEN MT.Channel END), 0) AS [Outbound_Handled]
    ,ISNULL(SUM(CASE WHEN MT.Channel = 'Outbound' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] END), 0) AS [Outbound_HandleTime]
    ,ISNULL(SUM(CASE WHEN MT.Channel = 'Outbound' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] + MT.[After Call Work] END), 0) AS [Outbound_HandleTimeW_ACW]
    ,(COUNT(CASE WHEN MT.Channel = 'Inbound' THEN MT.Channel END)
      + COUNT(CASE WHEN MT.Channel = 'Callback' THEN MT.Channel END)
      + COUNT(CASE WHEN MT.Channel = 'Outbound Campaign' THEN MT.Channel END)) AS [ACD_Handled]
    ,ISNULL(SUM(CASE WHEN MT.Channel = 'Inbound' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] END), 0)
     + ISNULL(SUM(CASE WHEN MT.Channel = 'Callback' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] END), 0)
     + ISNULL(SUM(CASE WHEN MT.Channel = 'Outbound Campaign' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] END), 0) AS [ACD_HandleTime]
    ,ISNULL(SUM(CASE WHEN MT.Channel = 'Inbound' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] + MT.[After Call Work] END), 0)
     + ISNULL(SUM(CASE WHEN MT.Channel = 'Callback' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] + MT.[After Call Work] END), 0)
     + ISNULL(SUM(CASE WHEN MT.Channel = 'Outbound Campaign' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] + MT.[After Call Work] END), 0)
     AS [ACD_HandleTimeW_ACW]
    ,ISNULL(COUNT(CASE WHEN MT.Channel = 'Inbound' THEN MT.Channel END), 0) AS [Inbound_Handled]
    ,ISNULL(SUM(CASE WHEN MT.Channel = 'Inbound' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] END), 0) AS [Inbound_HandleTime]
    ,ISNULL(SUM(CASE WHEN MT.Channel = 'Inbound' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] + MT.[After Call Work] END), 0) AS [Inbound_HandleTimeW_ACW]
    ,ISNULL(COUNT(CASE WHEN MT.Channel = 'Callback' THEN MT.Channel END), 0) AS [Callback_Handled]
    ,ISNULL(SUM(CASE WHEN MT.Channel = 'Callback' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] END), 0) AS [Callback_HandleTime]
    ,ISNULL(SUM(CASE WHEN MT.Channel = 'Callback' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] + MT.[After Call Work] END), 0) AS [Callback_HandleTimeW_ACW]
    ,ISNULL(COUNT(CASE WHEN MT.Channel = 'Outbound Campaign' THEN MT.Channel END), 0) AS [OC_Handled]
    ,ISNULL(SUM(CASE WHEN MT.Channel = 'Outbound Campaign' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] END), 0) AS [OC_HandleTime]
    ,ISNULL(SUM(CASE WHEN MT.Channel = 'Outbound Campaign' THEN MT.[Ring Time] + MT.[Hold Time] + MT.[Talk Time] + MT.[After Call Work] END), 0) AS [OC_HandleTimeW_ACW]
FROM
(
    SELECT 
        CONVERT(char(10),[DateTime],126) AS [DailyDate],
        [SkillTargetID] AS [Agent Id],
        SUM([LoggedOnTime]) AS [Logged On Time],
        SUM([NotReadyTime]) AS [Not Ready Time],
        'Timer' AS [Channel],
        NULL AS [Ring Time],
        NULL AS [Hold Time],
        NULL AS [Talk Time],
        NULL AS [After Call Work]
    FROM t_Agent_Interval
    WHERE ([DateTime] > '2025-10-26 00:00:00.000' AND [DateTime] < '2025-10-31 23:59:59.000')
      AND [SkillTargetID] IN (5217)
    GROUP BY CONVERT(char(10),[DateTime],126), SkillTargetID

    UNION ALL

    SELECT
        CONVERT(char(10),TCD.DateTime,126) AS [DailyDate],
        [AgentSkillTargetID] AS [Agent Id],
        NULL AS [Logged On Time],
        NULL AS [Not Ready Time],
        CASE 
            WHEN PeripheralCallType = 9 THEN 'Outbound'
            WHEN PeripheralCallType = 41 THEN 'Callback'
            WHEN PeripheralCallType = 2 AND SG.PeripheralName LIKE 'oc_%' THEN 'Outbound Campaign'
            ELSE 'Inbound'
        END AS [Channel],
        [RingTime] AS [Ring Time],
        [HoldTime] AS [Hold Time],
        [TalkTime] AS [Talk Time],
        [WorkTime] AS [After Call Work]
    FROM [dbo].[Termination_Call_Detail] TCD
         LEFT JOIN [prod_awdb].[dbo].[t_Skill_Group] SG ON TCD.SkillGroupSkillTargetID = SG.SkillTargetID
    WHERE ([DateTime] > '2025-10-26 00:00:00.000' AND [DateTime] < '2025-10-31 23:59:59.000')
      AND [AgentSkillTargetID] IN (5217)
      AND (
            PeripheralCallType IN (2, 41)
            OR (PeripheralCallType IN (9)
                AND RouterCallKey = 0
                AND TalkTime > 0
                AND ([DigitsDialed] NOT LIKE '+10000%'
                     AND [DigitsDialed] NOT LIKE '+1614355%'
                     AND [DigitsDialed] NOT LIKE '+1614722%')
               )
          )
) AS MT
LEFT JOIN [prod_awdb].[dbo].[t_Agent] AGT ON MT.[Agent Id] = AGT.SkillTargetID
LEFT JOIN [prod_awdb].[dbo].[t_Person] PER ON AGT.PersonID = PER.PersonID
GROUP BY MT.[DailyDate], MT.[Agent Id], PER.[LastName] + ', ' + PER.[FirstName];
