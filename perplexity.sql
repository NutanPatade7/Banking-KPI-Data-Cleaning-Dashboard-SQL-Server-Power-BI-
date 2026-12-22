

create database Power_BI_2

use Power_BI_2


------- Customers
CREATE TABLE dbo.Customers (
    CustomerID   int PRIMARY KEY,
    Name         varchar(100),
    Gender       varchar(10)  NULL,
    DateOfBirth  varchar(20),            -- text, so mixed formats are allowed
    Address      varchar(120) NULL,
    Email        varchar(100) NULL,
    Phone        varchar(40),
    AccountID    int                     -- not a true FK: dirty-data test
);

select * from Customers

------- Accounts
CREATE TABLE dbo.Accounts (
    AccountID   int PRIMARY KEY,
    CustomerID  int,                     -- not a strict FK: allows mismatches
    Type        nvarchar(20),
    OpenDate    varchar(20),             -- text, so mixed formats are allowed
    Status      varchar(15) NULL,
    Balance     decimal(18,2)
);


------- Transactions (no PK, so duplicates can be added later)
CREATE TABLE dbo.Transactions (
    TransactionID    int,
    AccountID        int,
    TransactionDate  varchar(20),        -- text, so mixed formats are allowed
    Type             varchar(20),
    Amount           decimal(18,2),
    Description      varchar(50) NULL,   -- NULL allowed (the data inserts NULLs)
    Currency         varchar(10)
);
     ----- not enforcing PK to allow duplicates


---- optionally , create a unique index on transactionID + actionID if desired ( not included here to allow duplicates


INSERT INTO Customers (CustomerID, Name, Gender, DateOfBirth, Address, Email, Phone, AccountID) VALUES
(1, 'Ajay Sharma', 'M', '1980-11-04', '123 Main St', NULL, '9891000001', 101),
(2, 'priya singh', NULL, '21-07-1975', '22B Park Road', 'priya@sample.com', '9891000002', 102),
(3, 'Sarah Khan', 'F', '1989/02/20', '', 'sarahkhan@email.com', '9891000003', 103),
(4, 'Mark Lee', 'M', '1995-05-14', '456 North Rd', 'markl@email.com', '9891000004', 104),
(5, 'NAdea KUmar', 'F', '04-12-1982', NULL, NULL, '9891000005', 105);


-- Accounts (outlier balances, inconsistent type case, mixed date formats, invalid CustomerID)
INSERT INTO Accounts (AccountID, CustomerID, Type, OpenDate, Balance) VALUES
(101, 1, 'SAVINGS',    '03/14/2013',      10000.00),
(102, 2, 'current',    '2011-06-20',    -157874.40),
(103, 3, 'Savings',    '2019/11/02',      0.00),
(104, 4, 'CURRENT',    '21-07-2018',        50.00),
(105, 99, 'Savings',   '07-05-2016',       14.75);      -- CustomerID 99 doesn't exist


-----------------------------------------------------------

-- Example: Generate 10,000 synthetic transactions with data issues
;WITH NumberedRows AS (
    SELECT 
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM
        sys.all_objects a
        CROSS JOIN sys.all_columns c
)
INSERT INTO Transactions (
    TransactionID, AccountID, TransactionDate, Type, Amount, Description, Currency
)
SELECT
    100000 + rn AS TransactionID,
    -- Some non-matching AccountIDs for referential issues
    CASE WHEN rn % 20 = 0 THEN 9999 ELSE 101 + (rn % 100) END AS AccountID,
    -- Mixed date formats
    CASE 
        WHEN rn % 3 = 0 THEN FORMAT(GETDATE() - (rn % 365), 'yyyy/MM/dd')
        ELSE CONVERT(VARCHAR(10), GETDATE() - (rn % 365), 105)
    END AS TransactionDate,
    -- Inconsistent Type capitalization
    CASE WHEN rn % 2 = 0 THEN 'Credit' ELSE 'DEBIT' END AS Type,
    -- Amount with negatives and outliers
    CASE 
        WHEN rn % 1000 = 0 THEN -99999.99       -- negative outlier
        WHEN rn % 250 = 0 THEN 1000000.99       -- positive outlier
        ELSE (ABS(CHECKSUM(NEWID())) % 5000) *
             CASE WHEN rn % 2 = 0 THEN 1 ELSE -1 END 
    END AS Amount,
    -- NULLs for descriptions, inconsistent case
    CASE 
        WHEN rn % 50 = 0 THEN NULL
        ELSE CASE WHEN rn % 2 = 0 THEN 'payment' ELSE 'Salary Credit' END
    END AS Description,
    -- Mixed currency cases
    CASE 
        WHEN rn % 3 = 0 THEN 'usd'
        WHEN rn % 5 = 0 THEN 'INR'
        ELSE 'USD'
    END AS Currency
FROM NumberedRows
WHERE rn <= 10000;


select * from Transactions

select * from Customers

select * from Accounts


UPDATE Accounts
SET OpenDate = 
    CASE
        WHEN TRY_CONVERT(date, OpenDate, 101) IS NOT NULL 
            THEN FORMAT(TRY_CONVERT(date, OpenDate, 101), 'MM/dd/yyyy')
        WHEN TRY_CONVERT(date, OpenDate, 23) IS NOT NULL    
            THEN FORMAT(TRY_CONVERT(date, OpenDate, 23), 'MM/dd/yyyy')
        WHEN TRY_CONVERT(date, OpenDate, 111) IS NOT NULL   
            THEN FORMAT(TRY_CONVERT(date, OpenDate, 111), 'MM/dd/yyyy')
        WHEN TRY_CONVERT(date, OpenDate, 105) IS NOT NULL  
            THEN FORMAT(TRY_CONVERT(date, OpenDate, 105), 'MM/dd/yyyy')
        WHEN TRY_CONVERT(date, OpenDate, 103) IS NOT NULL
            THEN FORMAT(TRY_CONVERT(date, OpenDate, 103), 'MM/dd/yyyy') 
        ELSE OpenDate  -- leave as is if unable to parse
    END;


--------------------------------------------------------------------------------

UPDATE Customers
SET DateOfBirth = 
    CASE
        WHEN TRY_CONVERT(date, DateOfBirth, 101) IS NOT NULL 
            THEN FORMAT(TRY_CONVERT(date, DateOfBirth, 101), 'MM/dd/yyyy')
        WHEN TRY_CONVERT(date, DateOfBirth, 23) IS NOT NULL    
            THEN FORMAT(TRY_CONVERT(date, DateOfBirth, 23), 'MM/dd/yyyy')
        WHEN TRY_CONVERT(date, DateOfBirth, 111) IS NOT NULL   
            THEN FORMAT(TRY_CONVERT(date, DateOfBirth, 111), 'MM/dd/yyyy')
        WHEN TRY_CONVERT(date, DateOfBirth, 105) IS NOT NULL  
            THEN FORMAT(TRY_CONVERT(date, DateOfBirth, 105), 'MM/dd/yyyy')
        WHEN TRY_CONVERT(date, DateOfBirth, 103) IS NOT NULL
            THEN FORMAT(TRY_CONVERT(date, DateOfBirth, 103), 'MM/dd/yyyy')
        ELSE DateOfBirth
    END;


    select * from Customers

    ------------------------------------------------------------------

    select * from Transactions


    UPDATE Transactions
SET Transactiondate = 
    CASE
        -- MM/DD/YYYY or MM-DD-YYYY
        WHEN TRY_CONVERT(date, Transactiondate, 101) IS NOT NULL 
            THEN FORMAT(TRY_CONVERT(date, Transactiondate, 101), 'MM/dd/yyyy')
        -- YYYY-MM-DD
        WHEN TRY_CONVERT(date, Transactiondate, 23) IS NOT NULL    
            THEN FORMAT(TRY_CONVERT(date, Transactiondate, 23), 'MM/dd/yyyy')
        -- YYYY/MM/DD
        WHEN TRY_CONVERT(date, Transactiondate, 111) IS NOT NULL   
            THEN FORMAT(TRY_CONVERT(date, Transactiondate, 111), 'MM/dd/yyyy')
        -- DD-MM-YYYY
        WHEN TRY_CONVERT(date, Transactiondate, 105) IS NOT NULL  
            THEN FORMAT(TRY_CONVERT(date, Transactiondate, 105), 'MM/dd/yyyy')
        -- DD/MM/YYYY
        WHEN TRY_CONVERT(date, Transactiondate, 103) IS NOT NULL
            THEN FORMAT(TRY_CONVERT(date, Transactiondate, 103), 'MM/dd/yyyy')
        ELSE Transactiondate
    END;


    select * from Transactions


    --------------------------------------------


select top 5 * from Transactions

select top 5 * from Customers

select top 5 * from Accounts


select * from INFORMATION_SCHEMA.columns where table_name like 'transactions'



SELECT
    t.TransactionID,
    t.AccountID AS Transaction_AccountID,
    t.TransactionDate,
    t.Type AS TransactionType,
    t.Amount,
    t.Description,
    t.Currency,
    a.AccountID AS Account_AccountID,
    a.CustomerID AS Account_CustomerID,
    a.Type AS AccountType,
    a.OpenDate,
    a.Balance,
    c.CustomerID,
    c.Name,
    c.Gender,
    c.DateOfBirth,
    c.Address,
    c.Email,
    c.Phone
INTO CombinedBankingDataset
FROM
    Transactions t
    Left JOIN Accounts a ON t.AccountID = a.AccountID
    Left JOIN Customers c ON a.CustomerID = c.CustomerID


	select * from CombinedBankingDataset




   