import { LightningElement,api,track } from 'lwc';

import getContractorDetails from '@salesforce/apex/AccountMainContractorController.getContractorDetails';

export default class GConnectDriverFinanceInfo extends LightningElement {
    @api recordId;

     @track paymentDetails = {
        accountHolderName:'',
        sortCode:'',
        accountNumber:''
      };
    
      // Dynamic data for Tax Details
    @track taxDetails = {
        vatStatus:'',
        utrStatus:'',
        vatNumber:'',
        utaNumber:'',
        vatEffectiveDate:''
      };


    connectedCallback(){
        // console.log("Record Id : " + this.recordId);
        this.finacialInformation(); 
    }

    finacialInformation(){

        getContractorDetails({recordId: this.recordId})
        .then(result => {

            this.recordData = JSON.parse(JSON.stringify(result[0]));
            console.log('this.recordData-->', JSON.stringify(this.recordData));
            
            // payment details field mapping
            this.paymentDetails.accountHolderName = this.recordData.hasOwnProperty('Bank_Account_Name__c') && this.recordData.Bank_Account_Name__c !== null ? this.recordData.Bank_Account_Name__c : 'N/A';
            this.paymentDetails.sortCode = this.recordData.hasOwnProperty('Sort_Code__c') && this.recordData.Sort_Code__c !== null ? this.recordData.Sort_Code__c : 'N/A';
            this.paymentDetails.accountNumber = this.recordData.hasOwnProperty('Bank_Account_No__c') && this.recordData.Bank_Account_No__c !== null ? this.recordData.Bank_Account_No__c : 'N/A';

            //tax details filed mapping
            
            this.taxDetails.vatStatus = this.recordData.hasOwnProperty('VAT_Registration__c') && this.recordData.VAT_Registration__c !== null ? this.recordData.VAT_Registration__c : 'N/A';
            this.taxDetails.utrStatus = this.recordData.hasOwnProperty('UTR_Registration_Status__c') && this.recordData.UTR_Registration_Status__c !== null ? this.recordData.UTR_Registration_Status__c : 'N/A';
            this.taxDetails.vatNumber = this.recordData.hasOwnProperty('VAT_Number') && this.recordData.VAT_Number !== null ? this.recordData.VAT_Number : 'N/A';
            this.taxDetails.utaNumber = this.recordData.hasOwnProperty('URT_Number_Entry__c') && this.recordData.URT_Number_Entry__c !== null ? this.recordData.URT_Number_Entry__c : 'N/A';
            
            if (this.recordData.hasOwnProperty('Effective_Date_of_VAT_Registration__c') && this.recordData.Effective_Date_of_VAT_Registration__c !== null) {
                this.taxDetails.vatEffectiveDate = this.formatDateToDDMMYYYY(this.recordData.Effective_Date_of_VAT_Registration__c);
            } else {
                this.taxDetails.vatEffectiveDate = 'N/A';
            }
            
        }).catch(error => {
            console.error("Error while fetching driver's Fiancial Information Data:: ",error);
        });
    }

    formatDateToDDMMYYYY(dateValue) {
        const date = new Date(dateValue);
        const day = String(date.getDate()).padStart(2, '0');
        const month = String(date.getMonth() + 1).padStart(2, '0');
        const year = date.getFullYear(); // Get full year
        return `${day}/${month}/${year}`; //  DD/MM/YYYY
    }
}