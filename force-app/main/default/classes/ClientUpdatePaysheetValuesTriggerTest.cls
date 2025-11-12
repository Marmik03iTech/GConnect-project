@isTest
public class ClientUpdatePaysheetValuesTriggerTest {
    @isTest
    static void testVATCalculation() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
        aed0n7__Company__c objComp1 = new aed0n7__Company__c();
        objComp1.Name = 'Test Comp1';
        objComp1.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp1.Financial_Year__c = '2019';
        objComp1.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp1;
        
        Account clientAccount = new Account(
            Name = 'Test Account',
            aedCn7__VAT_Registered__c = 'VAT Registered', // VAT Registered
            aed0n7__Company__c = objComp1.Id
        );
        insert clientAccount;

        // Create a Product (used for income and deductions in Pay_Sheet__c)
        Product2 product = new Product2(
            Name = 'Test Product',
            IsActive = true
        );
        insert product;

        // Create Product Tax Treatment record linking VAT code to product
        aed0n7__Product_Tax_Treatment__c productTaxTreatment = new aed0n7__Product_Tax_Treatment__c(
            aed0n7__Product__c = product.Id,
            aed0n7__Company__c = objComp1.Id,
            aed0n7__VAT_Code__c = 'TestVATCode',
            aed0n7__Tax_Treatment__c = 'Standard'
        );
        insert productTaxTreatment;

        // Create VAT record for VAT code
        aed0n7__VAT__c vatRecord = new aed0n7__VAT__c(
            aed0n7__Rate__c = 15 // VAT rate of 15%
        );
        insert vatRecord;

        // Associate VAT Code with Product Tax Treatment
        productTaxTreatment.aed0n7__VAT_Code__c = vatRecord.Id;
        update productTaxTreatment;

        // Step 2: Create Pay_Sheet__c records
        Pay_Sheet__c paySheet = new Pay_Sheet__c(
            Client_Account__c = clientAccount.Id,
            Income_1__c = product.Id,
            Income_1_Net_Amount__c = 1000,
            Deduction_1__c = product.Id,
            Deduction_1_Net_Amount__c = 500
        );
        insert paySheet;

        // Step 3: Trigger will be executed here (automatically during DML operations)

        // Step 4: Query the Pay_Sheet__c record after insert to check VAT calculations
        Pay_Sheet__c paySheetAfterInsert = [SELECT Id, Income_1_VAT__c, Deduction_1_VAT__c 
                                            FROM Pay_Sheet__c WHERE Id = :paySheet.Id];

        // Step 5: Assert that VAT was calculated correctly for income and deduction
        Decimal expectedIncomeVAT = 1000 * 15 / 100; // 15% VAT on 1000
        Decimal expectedDeductionVAT = 500 * 15 / 100; // 15% VAT on 500

        System.assertEquals(expectedIncomeVAT, paySheetAfterInsert.Income_1_VAT__c, 'Income VAT should be calculated correctly.');
        System.assertEquals(expectedDeductionVAT, paySheetAfterInsert.Deduction_1_VAT__c, 'Deduction VAT should be calculated correctly.');
    }

    @isTest
    static void testNoVATForNonVATRegisteredAccount() {
        // Create Account with non-VAT registered status
         aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
        aed0n7__Company__c objComp1 = new aed0n7__Company__c();
        objComp1.Name = 'Test Comp1';
        objComp1.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp1.Financial_Year__c = '2019';
        objComp1.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp1;
        
        Account clientAccountNonVAT = new Account(
            Name = 'Non-VAT Account',
            aedCn7__VAT_Registered__c = 'Not Registered', // Not VAT Registered
            aed0n7__Company__c = objComp1.Id
        );
        insert clientAccountNonVAT;

        // Create a Product (used for income and deductions in Pay_Sheet__c)
        Product2 product = new Product2(
            Name = 'Test Product Non-VAT',
            IsActive = true
        );
        insert product;

        // Create Pay_Sheet__c record for the non-VAT registered account
        Pay_Sheet__c paySheetNonVAT = new Pay_Sheet__c(
            Client_Account__c = clientAccountNonVAT.Id,
            Income_1__c = product.Id,
            Income_1_Net_Amount__c = 1000,
            Deduction_1__c = product.Id,
            Deduction_1_Net_Amount__c = 500
        );
        insert paySheetNonVAT;

        // Step 4: Query the Pay_Sheet__c record after insert to check VAT calculations
        Pay_Sheet__c paySheetAfterInsertNonVAT = [SELECT Id, Income_1_VAT__c, Deduction_1_VAT__c 
                                                   FROM Pay_Sheet__c WHERE Id = :paySheetNonVAT.Id];

        // Step 5: Assert that VAT is 0 for both income and deduction (since account is not VAT registered)
        System.assertEquals(0, paySheetAfterInsertNonVAT.Income_1_VAT__c, 'Income VAT should be 0 for non-VAT registered account.');
        System.assertEquals(0, paySheetAfterInsertNonVAT.Deduction_1_VAT__c, 'Deduction VAT should be 0 for non-VAT registered account.');
    }
}