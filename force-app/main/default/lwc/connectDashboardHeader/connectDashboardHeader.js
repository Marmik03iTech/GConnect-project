import { LightningElement, api, wire,track } from 'lwc';
import connectRedandBlacklogo from '@salesforce/resourceUrl/connectRedandBlacklogo';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import CONTACT_ID from "@salesforce/schema/User.ContactId";
import USER_ID from "@salesforce/user/Id";
import { NavigationMixin } from 'lightning/navigation';
import MCLogoDetail from '@salesforce/apex/MainContractorController.getMCLogoDetail';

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
           
            this.user = data;
            this.recordId = getFieldValue(this.user, CONTACT_ID);
            console.log('@@',this.user);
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
          
        } else if (error) {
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

                    .dashboardFrameWrapper {
                        height: calc(100vh - 70px) !important;
                    }
                    .slds-tabs_default.js-tabset.forceCommunityTabLayout div[aria-labelledby="2__item"] {
                        height: calc(100vh - 70px) !important;
                    }
                    .searchBarMC lightning-input input {
                        border: 0;
                        padding-right: 30px;
                        height: 40px;
                        background-color: #FAF7F5;
                        border-radius: 8px;
                    }
                    lightning-button-icon button {
                        border: 0 !important;
                    }

                `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 100);


    }

    

    dropdownClass = 'dropdown';

    userDropdown() {
        this.dropdownClass = this.dropdownClass === 'dropdown' ? 'dropdown show' : 'dropdown';
    }

    handleLogout(event) {
        event.preventDefault();
                
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/login'
            }
        });
    }
    onSearchKeyPress(event){
        this.searchValue = event.target.value;
        if (event.key === 'Enter') {
            this.handleSearchKeyword();
        }
    }
    onSearchTermChange(event) {
        this.searchValue = event.target.value;
    }
     // call apex method on button click 
     handleSearchKeyword() {
        console.log("onsearch button click");
        console.log('seachValue',this.searchValue);
        if(this.searchValue != ''){
        sessionStorage.setItem('searchTerm',this.searchValue)
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/global-search/' + this.searchValue
            }
        });
        }
    }

}