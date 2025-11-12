import { LightningElement, track, wire } from 'lwc';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';
import USER_ID from "@salesforce/user/Id";
import getAccountAndCompanyData from '@salesforce/apex/AccountMainContractorController.getAccountAndCompanyData';
import getMCandSCDetails from '@salesforce/apex/AccountMainContractorController.getMCandSCDetails';
import getUserContact from '@salesforce/apex/AccountMainContractorController.getUserContact';

export default class GConnectDashboard extends LightningElement {


    profilePic = `${HEADER_ICONS}/HeaderIcons/DefaultProfilePic.png`;

    @track accountData = [];
    @track contactData = [];
    @track companyData = [];
    @track todaysDate;
    @track visibleNewContractorModal = false;
    @track contractorData
    @track companyName;

    @wire(getAccountAndCompanyData, { userId: USER_ID })
    wiredData({ error, data }) {
        if (data) {

            this.accountData = data.accountData;
            this.contactData = data.contactData;
            this.companyData = data.companyData;
            this.companyName = this.companyData[0].Name;
            let profileImage = this.companyData[0].DSP_Logo__c;
            this.profilePic = profileImage;
            this.currentContactId = this.contactData[0].Id;

        } else if (error) {
            this.accountData = [];
            this.contactData = [];
            this.companyData = [];

        }
    }

    connectedCallback() {
        this.todaysDate = this.getFormattedDate(new Date());

        getUserContact({ userId: USER_ID })
            .then(result => {
                this.contactId = result;

                getMCandSCDetails({ contactId: this.contactId,scStatusList: null })
                .then(result => {
                    this.contractorData = JSON.parse(JSON.stringify(result));
                })
                .catch(error => {
                    console.error('Error fetching depot records:', error);
                });

            });
    }

    getFormattedDate(date) {
        const day = new Intl.DateTimeFormat('en-US', { weekday: 'long' }).format(date);
        const month = new Intl.DateTimeFormat('en-US', { month: 'long' }).format(date);
        const dayOfMonth = date.getDate();
        const suffix = this.getOrdinalSuffix(dayOfMonth);
        return `${day}, ${dayOfMonth}${suffix} ${month}`;
    }

    getOrdinalSuffix(day) {
        if (day > 3 && day < 21) return 'th';
        switch (day % 10) {
            case 1: return 'st';
            case 2: return 'nd';
            case 3: return 'rd';
            default: return 'th';
        }
    }

    handleAddContractor(event) {
        this.visibleNewContractorModal = true;
    }

    handleDownloadGNumber() {
        //console.log('this.contractorData-->', JSON.stringify(this.contractorData));
        // Create CSV header and rows
        let csvContent = "Name,Generate_ID__c\n";
        // Sort contractorData in ascending order by Name
        //let sortedData = [...this.contractorData].sort((a, b) => a.Name.localeCompare(b.Name));
        let sortedData = [...this.contractorData]
            .filter(record => record.SC_Status__c === 'Engaged')
            .sort((a, b) => a.Client_Name__c.localeCompare(b.Client_Name__c));
        
        sortedData.forEach(record => {
            if(record.Client_Name__c !== undefined && record.Gconnect_Account__c !== undefined ){
                csvContent += `${record.Client_Name__c},${record.Gconnect_Account__r.Generate_ID__c}\n`;
            }
        });
        
        // Create a Blob from the CSV content
        const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
       
        // Use FileReader to read blob as Data URL
        const reader = new FileReader();
        
        reader.onload = (event) => {
            const downloadLink = document.createElement('a');
            
            downloadLink.href = event.target.result;
            downloadLink.download = this.contractorData[0].Gconnect_Account__r.Main_Contractor__r.Name + '_G-Number_Report.csv';

            // Append the link to the shadow DOM container and click it
            this.template.querySelector('.downloadContainer').appendChild(downloadLink);
            downloadLink.click();

            // Clean up by removing the link after download
            this.template.querySelector('.downloadContainer').removeChild(downloadLink);
        };

        reader.readAsDataURL(blob); // Read blob as Data URL for download compatibility
    }
    

    closeModal() {
        this.visibleNewContractorModal = false;
    }

    handleFinished(event) {
        this.visibleNewContractorModal = false;
    }


}