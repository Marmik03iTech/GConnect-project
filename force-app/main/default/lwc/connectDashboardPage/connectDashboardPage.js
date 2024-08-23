import { LightningElement, api, wire,track } from 'lwc';
import connectRedandBlacklogo from '@salesforce/resourceUrl/connectRedandBlacklogo';
import MCandSCDetails from '@salesforce/apex/MainContractorController.getMCandSCDetails';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import CONTACT_ID from "@salesforce/schema/User.ContactId";
import USER_ID from "@salesforce/user/Id";
import { NavigationMixin } from 'lightning/navigation';
import MCLogoDetail from '@salesforce/apex/MainContractorController.getMCLogoDetail';
import getMCDepotDetails from '@salesforce/apex/MainContractorController.getMCDeplortWiseCount';

export default class ConnectDashboardPage extends NavigationMixin(LightningElement) {

    connectRedandBlacklogo = connectRedandBlacklogo;
    recordId;
    spinner = false;
    totalSCRecord = '0';
    totalInactiveRecord = '0';
    totalOnboardingRecord = '0';
    totalEngaged = '0';
    totalDisengaged = '0';
    isNewContractor = false;
    @track DSPNavbarLogo;
    @track depotRecords = [];

    @wire(getRecord, { recordId: USER_ID, fields: [CONTACT_ID] })
    getUserInformation({ error, data }) {
        if (data) {
            this.spinner = true;
            this.user = data;
                    
            this.recordId = getFieldValue(this.user, CONTACT_ID);
            console.log('user @@',this.user);
            getMCDepotDetails({ contactId: this.recordId })
            .then(result => {
                this.depotRecords = JSON.parse(result);
                for(var i in this.depotRecords){
                    this.depotRecords[i].per=0;
                    if(this.depotRecords[i].totalContractor!=0){
                        this.depotRecords[i].per= this.depotRecords[i].engagedContractor/this.depotRecords[i].totalContractor
                    }
                    this.depotRecords[i].per="Width : "+(this.depotRecords[i].per*100)+"%"
                    
                }
                console.log('this.depotRecords:', this.depotRecords);
            })
            .catch(error => {
                console.error('Error fetching depot records:', error);
            });

            MCLogoDetail({ contactId: this.recordId })
                .then((response) => {
                if (response != null) {
                        const parsedResponse = JSON.parse(response);
                        let row = parsedResponse[0].DSP_Logo__c;
                        this.DSPNavbarLogo = row;
                }
                
            })
            .catch((error) => {
                        console.log('Error:', error);
                });

            this.loadSCDetailsFromApex()
                .then(() => {
                    setTimeout(() => {
                            this.spinner = false;
                    }, 1000); 
                        // Hide spinner when data is loaded successfully
                })
                .catch((error) => {
                    console.error('Error loading SC details:', error);
                    this.spinner = false; // Hide spinner if there's an error
                });
            // MCandSCDetails({ contactId: this.recordId })
            //     .then((response) => {
            //         if (response != null) {
            //             const parsedResponse = JSON.parse(response);
            //             console.log('response@@@',parsedResponse);  
                        
            //             this.totalSCRecord = parsedResponse.length;
            //             parsedResponse.forEach(account => {
            //                 if (account.SC_Status__c === 'Onboarding' || account.SC_Status__c === 'Onboarding Initiated' || account.SC_Status__c === 'Contracts Pending' || account.SC_Status__c === 'Contracts Sent' || account.SC_Status__c === 'Documents Completed') {
            //                     this.totalOnboardingRecord++;
            //                 } else if (account.SC_Status__c === 'Engaged') {
            //                     this.totalEngaged++;
            //                 }
            //                 else if (account.SC_Status__c === 'Disengaged') {
            //                     this.totalDisengaged++;
            //                 }
            //             });
            //         }
            //         this.spinner = false;
            //     })
            //     .catch((error) => {
            //         console.log('Error:', error);
            //         this.spinner = false;
            //     });

        }else if (error) {
            this.error = error;
        }
    }

    connectedCallback() {
            
        const style = document.createElement('style');
        style.innerText = `
        
                    .welcome_part .slds-col {
                        padding-left: 0 !important;
                        padding-right: 0 !important;
                    }

                `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 100);


    }

    loadSCDetailsFromApex() {
        return new Promise((resolve, reject) => {
            MCandSCDetails({ contactId: this.recordId })
            .then((response) => {
                if (response != null) {
                    const parsedResponse = JSON.parse(response);
                    console.log('response@@@', parsedResponse);
                    this.totalSCRecord = parsedResponse.length;
                    parsedResponse.forEach(account => {
                        if (account.SC_Status__c === 'Onboarding' || account.SC_Status__c === 'Onboarding Initiated' || account.SC_Status__c === 'Contracts Pending' || account.SC_Status__c === 'Contracts Sent' || account.SC_Status__c === 'Documents Completed') {
                            this.totalOnboardingRecord++;
                        } else if (account.SC_Status__c === 'Engaged') {
                            this.totalEngaged++;
                        } else if (account.SC_Status__c === 'Disengaged') {
                            this.totalDisengaged++;
                        }
                    });
                }
                resolve(); // Resolve the Promise when data is successfully loaded
            })
            .catch((error) => {
                console.log('Error:', error);
                reject(error); // Reject the Promise if there is an error
            });
        });
    }

    get contactId() {
        if (this.user && this.user.data) {
            this.recordId = getFieldValue(this.user.data, CONTACT_ID);
            return this.recordId;
        }
        return null;
    }

    openNewContractorModel() {
        this.isNewContractor = true;
    }

    hideModalBox() {
        this.isNewContractor = false;
    }

    closeModal() {
        this.isNewContractor = false;
    }
    createnewSC() {
        this.isNewContractor = true;
    }
    handleFinished(event) {
        this.isNewContractor = false;
        console.log('Finished status:', event.detail);
    }


}