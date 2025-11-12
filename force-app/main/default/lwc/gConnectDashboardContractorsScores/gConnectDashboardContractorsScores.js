import { LightningElement, track } from 'lwc';
import USER_ID from "@salesforce/user/Id";
import getMCandSCDetails from '@salesforce/apex/AccountMainContractorController.getMCandSCDetails';
import getUserContact from '@salesforce/apex/AccountMainContractorController.getUserContact';

export default class GConnectDashboardContractorsScores extends LightningElement {
    @track contactId;
    @track data;
    @track TotalSCContractor = 0;
    @track EngagedContractors = 0;
    @track TotalOnboardingRecord = 0;
    @track TotalDisengagedRecord = 0;
    @track TotalDormantRecord = 0;

    connectedCallback() {
        console.log('USER_ID-->', USER_ID);
        
        getUserContact({ userId: USER_ID })
            .then(result => {
                console.log('result-->', result);
                this.contactId = result;

                getMCandSCDetails({ contactId: this.contactId, scStatusList: null })
                .then(result => {
										if (result != null) {
												this.data = JSON.parse(JSON.stringify(result));
												this.TotalSCContractor = this.data.length;
												for(let x in this.data){
														if(this.data[x].SC_Status__c == 'Engaged'){
																this.EngagedContractors++;
														}

														if (this.data[x].SC_Status__c === 'Onboarding' || this.data[x].SC_Status__c === 'Onboarding Initiated' || this.data[x].SC_Status__c === 'Contracts Pending' || this.data[x].SC_Status__c === 'Contracts Sent' || this.data[x].SC_Status__c === 'Documents Completed') {
																		this.TotalOnboardingRecord++;
														}

														if(this.data[x].SC_Status__c == 'Disengaged'){
																this.TotalDisengagedRecord++;
														}

														if(this.data[x].SC_Status__c == 'Dormant'){
																this.TotalDormantRecord++;
														}
												}
										}

                })
                .catch(error => {
                    console.error('Error fetching depot records:', error);
                });

            });
    }

}