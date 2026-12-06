USE HealthcareIoT;
GO

-- 1. End-to-end reconciliation audit
SELECT dataset_name, raw_rows, clean_rows, flagged_clean_rows, rejected_rows, warehouse_rows, reconciliation_status, notes
FROM dq.LoadAudit
ORDER BY audit_id;

-- 2. Quarantine breakdown
SELECT source_dataset, rejection_reason, COUNT(*) AS rejected_count
FROM dq.RejectedRecords
GROUP BY source_dataset, rejection_reason
ORDER BY source_dataset, rejected_count DESC;

-- 3. Accepted-with-DQ-flag / standardized attribute audit
SELECT source_dataset, issue_type, disposition, COUNT(*) AS issue_count
FROM dq.ValidationIssues
GROUP BY source_dataset, issue_type, disposition
ORDER BY source_dataset, issue_count DESC;

-- 4. Warehouse dimension & fact counts
SELECT 'DimPatient' AS TableName, COUNT(*) AS TotalRows FROM dbo.DimPatient
UNION ALL SELECT 'DimDevice', COUNT(*) FROM dbo.DimDevice
UNION ALL SELECT 'DimWard', COUNT(*) FROM dbo.DimWard
UNION ALL SELECT 'DimDateTime', COUNT(*) FROM dbo.DimDateTime
UNION ALL SELECT 'DimAssignment', COUNT(*) FROM dbo.DimAssignment
UNION ALL SELECT 'FactVitalReadings', COUNT(*) FROM dbo.FactVitalReadings
UNION ALL SELECT 'FactDeviceStatusEvents', COUNT(*) FROM dbo.FactDeviceStatusEvents;
GO
