USE DWH;
GO

USE DWH;
GO

CREATE PROCEDURE BalancePerCustomer
    @name VARCHAR(100)
AS
BEGIN
    SELECT
        dc.CustomerName,
        da.AccountType,
        da.Balance,
        CAST(da.Balance AS BIGINT) +
        COALESCE(
            SUM(
                CASE
                    WHEN ft.TransactionType = 'DEPOSIT'
                        THEN ft.Amount
                    ELSE -ft.Amount
                END
            ), 0
        ) AS CurrentBalance
    FROM DimAccount da
    INNER JOIN DimCustomer dc
        ON da.CustomerID = dc.CustomerID
    LEFT JOIN FactTransaction ft
        ON da.AccountID = ft.AccountID
    WHERE da.Status = 'Active'
      AND dc.CustomerName LIKE '%' + @name + '%'
    GROUP BY
        dc.CustomerName,
        da.AccountType,
        da.Balance
END;
 
EXEC BalancePerCustomer @name = 'Shelly'