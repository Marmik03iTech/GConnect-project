@isTest
public class ImageUploaderControllerTest {
	
    
   @isTest
    public static void testMethod1(){
        
        //Get Account Record Type Id
        
        Id accClientRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Client').getRecordTypeId();
        Id accMCRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Main Contractor').getRecordTypeId();
        
        
        //Main Contractor Account
        Account accMCRec = new Account();
        accMCRec.Name = 'Main Contractor Account';
        accMCRec.RecordTypeId = accMCRecordTypeId;
        insert accMCRec;
        
        //Legislation Record
		aed0n7__Tax_Legislation__c taxleg = new aed0n7__Tax_Legislation__c();
        taxleg.Name = 'test tax';
        taxleg.aed0n7__Short_Code__c = 'test';
        insert taxleg;
        
        //Company Record 
		aed0n7__Company__c company = new aed0n7__Company__c();
        company.Name = 'test company';
        company.aed0n7__Financial_Year_Start_Date__c = Date.today();
        company.aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10);
        company.aed0n7__VAT_Registration_Number__c = 'test111';
        company.aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly';
        company.aed0n7__Tax_Legislation__c = taxleg.Id;
        insert company;
        
        //Analysis Record
        aed0n7__Analysis_1__c analysisRec = new aed0n7__Analysis_1__c();
        analysisRec.Name = 'Test Depot';
        analysisRec.aed0n7__Account__c = accMCRec.Id;
        analysisRec.aed0n7__Company__c = company.Id;
        analysisRec.aed0n7__Description__c = 'Test Description';
        analysisRec.Main_Contractor__c = accMCRec.Id;
		insert analysisRec;
        
        //Client Record
       	Account clientRec = new Account();
        clientRec.Name = 'Client Account1';
        clientRec.First_Name__c = 'Client';
        clientRec.Last_Name__c = 'Record1';
        clientRec.Main_Contractor__c = accMCRec.Id;
        clientRec.Email__c = 'test@test.com';
        clientRec.Phone = '1234567809';
        clientRec.SC_Depot__c = analysisRec.Id;
        clientRec.Preffered_Language__c = 'English';
        insert clientRec;
        
        Account clientRec2 = new Account();
        clientRec2.Name = 'Client Account2';
        clientRec2.First_Name__c = 'Client';
        clientRec2.Last_Name__c = 'Record2';
        clientRec2.Main_Contractor__c = accMCRec.Id;
        clientRec2.Email__c = 'test@test2.com';
        clientRec2.Phone = '1234567802';
        clientRec2.SC_Depot__c = analysisRec.Id;
        clientRec2.Preffered_Language__c = 'English';
        insert clientRec2;
        
        Account clientRec3 = new Account();
        clientRec3.Name = 'Client Account3';
        clientRec3.First_Name__c = 'Client';
        clientRec3.Last_Name__c = 'Record3';
        clientRec3.Main_Contractor__c = accMCRec.Id;
        clientRec3.Email__c = 'test@test3.com';
        clientRec3.Phone = '1234567803';
        clientRec3.SC_Depot__c = analysisRec.Id;
        clientRec3.Preffered_Language__c = 'English';
        insert clientRec3;
        
        //Base64 Data
        String base64Data = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABgAAAAYCAYAAADgdz34AAAABHNCSVQICAgIfAhkiAAAAAlwSFlzAAAApgAAAKYB3X3/OAAAABl0RVh0U29mdHdhcmUAd3d3Lmlua3NjYXBlLm9yZ5vuPBoAAANCSURBVEiJtZZPbBtFFMZ/M7ubXdtdb1xSFyeilBapySVU8h8OoFaooFSqiihIVIpQBKci6KEg9Q6H9kovIHoCIVQJJCKE1ENFjnAgcaSGC6rEnxBwA04Tx43t2FnvDAfjkNibxgHxnWb2e/u992bee7tCa00YFsffekFY+nUzFtjW0LrvjRXrCDIAaPLlW0nHL0SsZtVoaF98mLrx3pdhOqLtYPHChahZcYYO7KvPFxvRl5XPp1sN3adWiD1ZAqD6XYK1b/dvE5IWryTt2udLFedwc1+9kLp+vbbpoDh+6TklxBeAi9TL0taeWpdmZzQDry0AcO+jQ12RyohqqoYoo8RDwJrU+qXkjWtfi8Xxt58BdQuwQs9qC/afLwCw8tnQbqYAPsgxE1S6F3EAIXux2oQFKm0ihMsOF71dHYx+f3NND68ghCu1YIoePPQN1pGRABkJ6Bus96CutRZMydTl+TvuiRW1m3n0eDl0vRPcEysqdXn+jsQPsrHMquGeXEaY4Yk4wxWcY5V/9scqOMOVUFthatyTy8QyqwZ+kDURKoMWxNKr2EeqVKcTNOajqKoBgOE28U4tdQl5p5bwCw7BWquaZSzAPlwjlithJtp3pTImSqQRrb2Z8PHGigD4RZuNX6JYj6wj7O4TFLbCO/Mn/m8R+h6rYSUb3ekokRY6f/YukArN979jcW+V/S8g0eT/N3VN3kTqWbQ428m9/8k0P/1aIhF36PccEl6EhOcAUCrXKZXXWS3XKd2vc/TRBG9O5ELC17MmWubD2nKhUKZa26Ba2+D3P+4/MNCFwg59oWVeYhkzgN/JDR8deKBoD7Y+ljEjGZ0sosXVTvbc6RHirr2reNy1OXd6pJsQ+gqjk8VWFYmHrwBzW/n+uMPFiRwHB2I7ih8ciHFxIkd/3Omk5tCDV1t+2nNu5sxxpDFNx+huNhVT3/zMDz8usXC3ddaHBj1GHj/As08fwTS7Kt1HBTmyN29vdwAw+/wbwLVOJ3uAD1wi/dUH7Qei66PfyuRj4Ik9is+hglfbkbfR3cnZm7chlUWLdwmprtCohX4HUtlOcQjLYCu+fzGJH2QRKvP3UNz8bWk1qMxjGTOMThZ3kvgLI5AzFfo379UAAAAASUVORK5CYII=';
        List<String> imageDataList = new List<String>();
        imageDataList.add(base64Data);
        
        // Parameter Data 
        String fileName = 'UploadedFile.png';
        String contentType = 'image/png';
        
        //Call the Methods
       	Test.startTest(); 
        	ImageUploaderController.saveCapturedImages(clientRec.Id, imageDataList);
        	ImageUploaderController.saveUplodededFiles(clientRec2.Id, fileName, base64Data.replace('data:image/png;base64,', ''), contentType);
        	ImageUploaderController.saveProfilePhoto(clientRec3.Id, base64Data.replace('data:image/png;base64,', ''), '.png');
        Test.stopTest();
        
        // Verify the results of saveCapturedImages() Method
        List<ContentVersion> insertedContentVersions = [SELECT Id, Title, PathOnClient, FirstPublishLocationId FROM ContentVersion WHERE Title = 'Captured Image'];
        System.assertEquals(1, insertedContentVersions.size(), 'One ContentVersion should be inserted.');
        System.assertEquals('Captured Image', insertedContentVersions[0].Title, 'ContentVersion Title should be "Captured Image".');
        System.assertEquals('CapturedImage.png', insertedContentVersions[0].PathOnClient, 'ContentVersion PathOnClient should be "CapturedImage.png".');
        System.assertEquals(clientRec.Id, insertedContentVersions[0].FirstPublishLocationId, 'FirstPublishLocationId should match the Client Account Id.');
        
        
        
        
    }
    
}