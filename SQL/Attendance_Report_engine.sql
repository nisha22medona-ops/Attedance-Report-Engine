/*
Project: Attendance Report Engine
Author: Nisha Medona Dsouza

Description:
This stored procedure dynamically generates employee attendance reports
based on a given date range. It automatically selects between
EmpAttendanceDetail (current month) and EmpAttendanceDetailYtd (previous months),
builds day-wise dynamic columns, and extends reporting until the month's end.
*/

CREATE PROCEDURE Get_Attendance_Report
(
    @StartDate DATE,
    @EndDate DATE
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Step 1: Determine tables dynamically
    DECLARE @CurrentMonth INT = MONTH(GETDATE());
    DECLARE @SelectedMonth INT = MONTH(@StartDate);
    DECLARE @SelectedTable NVARCHAR(50);

    IF @SelectedMonth = @CurrentMonth
        SET @SelectedTable = 'EmpAttendanceDetail';
    ELSE
        SET @SelectedTable = 'EmpAttendanceDetailYtd';

    -- Step 2: Build dynamic day-wise columns
    DECLARE @MaxSrNo INT = (
        SELECT MAX(SrNo) FROM EmpAttendanceDetail
    );

    DECLARE @DynamicColumns NVARCHAR(MAX) = '';
    DECLARE @i INT = 1;

    WHILE @i <= @MaxSrNo
    BEGIN
        SET @DynamicColumns += QUOTENAME('D' + CAST(@i AS VARCHAR)) + ',';
        SET @i += 1;
    END

    SET @DynamicColumns = LEFT(@DynamicColumns, LEN(@DynamicColumns) - 1);

    -- Step 3: Build final dynamic SQL
    DECLARE @SQL NVARCHAR(MAX) = '
        SELECT EmpCode, ' + @DynamicColumns + '
        FROM (
            SELECT EmpCode, ''D'' + CAST(SrNo AS VARCHAR) AS DayCol, AttTyp
            FROM ' + @SelectedTable + '
            WHERE AttDate BETWEEN ''' + CAST(@StartDate AS VARCHAR) + ''' AND ''' + CAST(@EndDate AS VARCHAR) + '''
        ) AS src
        PIVOT (
            MAX(AttTyp) FOR DayCol IN (' + @DynamicColumns + ')
        ) AS pvt;
    ';

    EXEC(@SQL);
END;
