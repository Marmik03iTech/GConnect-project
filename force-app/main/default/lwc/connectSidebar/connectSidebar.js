import { LightningElement,wire,api ,track  } from 'lwc';
import { NavigationMixin,CurrentPageReference  } from 'lightning/navigation';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import connectRedandBlacklogo from '@salesforce/resourceUrl/connectRedandBlacklogo';
import CONTACT_ID from "@salesforce/schema/User.ContactId";
import USER_ID from "@salesforce/user/Id";
export default class ConnectSidebar extends NavigationMixin(LightningElement) {

    connectRedandBlacklogo = connectRedandBlacklogo;
    //selectedNav = 'dashboard';
    selectedNav;
    isNewContractor =false;
    recordId;
    spinner = false;
    @wire(CurrentPageReference)
    currentPageReference;

    @track showAdditionalItems = false;


    @wire(getRecord, { recordId: USER_ID, fields: [CONTACT_ID] })
    user;

    connectedCallback(){
        this.spinner = true;
        console.log('Record Id in sidebar:');
        if (this.user && this.user.data) {
            this.recordId = getFieldValue(this.user.data, CONTACT_ID);
            console.log('Record Id in sidebar:--not get ', this.recordId);
            this.spinner = false;
        } else {
            // Data is not loaded yet, set a timeout to check again
            setTimeout(() => {
                if (this.user && this.user.data) {
                    this.recordId = getFieldValue(this.user.data, CONTACT_ID);
                    console.log('Record Id in sidebar:--not get recordId', this.recordId);
                    this.spinner = false;
                }
            }, 3000); // Set timeout for 1 second (adjust as needed)
        }
        if(this.currentPageReference.attributes.name == 'Home'){
            this.selectedNav='dashboard';
        }
        if(this.currentPageReference.attributes.name == 'contractors__c'){
            this.selectedNav='contractors';
        }
        if(this.currentPageReference.attributes.name == 'finance__c'){
            this.selectedNav='finance';
        }
        if(this.currentPageReference.attributes.name == 'compliance__c'){
            this.selectedNav='compliance';
        }
        if(this.currentPageReference.attributes.name == 'reports__c'){
            this.selectedNav='reports';
        }
        if(this.currentPageReference.attributes.name == 'rota__c'){
            this.selectedNav='rota';
        }

        const style = document.createElement('style');
                    style.innerText = `
                    .cCenterPanel {
                        max-width: unset !important;
                        margin: 0 !important;
                        padding: 0 !important;
                        height:100% !important;
                    }                    
                    .DESKTOP {
                        /*display:none !important*/
                    }
                    .slds-col--padded {
                        padding: 0 !important;
                    }

                    // .slds-col--padded.slds-large-size--4-of-12{
                    //     width: 15%;
                    //     box-shadow: 0 0px 7px rgba(0,0,0,0.19), 0 0px 0px rgba(0,0,0,0.23);                        
                    // }
                    // .slds-col--padded.slds-large-size--8-of-12{
                    //     width: 85%;
                    // }

                    // @media (min-width: 770px) and (max-width: 1144px) {
                    //     .slds-col--padded.slds-large-size--4-of-12 {
                    //         width: 15%;
                    //         box-shadow: 0 0px 7px rgba(0, 0, 0, 0.19), 0 0px 0px rgba(0, 0, 0, 0.23);
                    //     }
                    //     .slds-col--padded.slds-large-size--8-of-12 {
                    //         width: 85%;
                    //     }
                    // }

                    @media (min-width: 930px) and (max-width: 1200px) {
                        .slds-col--padded.slds-large-size--4-of-12 {
                            width: 25%;
                            box-shadow: 0 0px 7px rgba(0, 0, 0, 0.19), 0 0px 0px rgba(0, 0, 0, 0.23);
                        }
                        .slds-col--padded.slds-large-size--8-of-12 {
                            width: 75%;
                        }
                    }

                    @media (min-width: 1201px) and (max-width: 1429px) {
                        .slds-col--padded.slds-large-size--4-of-12 {
                            width: 20%;
                            box-shadow: 0 0px 7px rgba(0, 0, 0, 0.19), 0 0px 0px rgba(0, 0, 0, 0.23);
                        }
                        .slds-col--padded.slds-large-size--8-of-12 {
                            width: 80%;
                        }
                    }

                    @media (min-width: 1430px) and (max-width: 1600px) {
                        .slds-col--padded.slds-large-size--4-of-12 {
                            width: 17%;
                            box-shadow: 0 0px 7px rgba(0, 0, 0, 0.19), 0 0px 0px rgba(0, 0, 0, 0.23);
                        }
                        .slds-col--padded.slds-large-size--8-of-12 {
                            width: 83%;
                        }
                    }

                    @media (min-width: 1601px) and (max-width: 1900px) {
                        .slds-col--padded.slds-large-size--4-of-12 {
                            width: 15%;
                            box-shadow: 0 0px 7px rgba(0, 0, 0, 0.19), 0 0px 0px rgba(0, 0, 0, 0.23);
                        }
                        .slds-col--padded.slds-large-size--8-of-12 {
                            width: 85%;
                        }
                    }

                    @media (min-width: 1901px) and (max-width: 2040px) {
                        .slds-col--padded.slds-large-size--4-of-12 {
                            width: 12%;
                            box-shadow: 0 0px 7px rgba(0, 0, 0, 0.19), 0 0px 0px rgba(0, 0, 0, 0.23);
                        }
                        .slds-col--padded.slds-large-size--8-of-12 {
                            width: 88%;
                        }
                    }

                    lightning-vertical-navigation-item-icon a{
                        color: black !important;
                    }
                    lightning-vertical-navigation-item-icon.slds-is-active a{
                        background-color: #D5493D;
                        border-radius: 8px;
                        box-shadow: unset !important;
                        color: white !important;
                    }
                    lightning-vertical-navigation-item-icon a:hover{
                        box-shadow: unset !important;
                    }
                    lightning-vertical-navigation-item-icon a:focus-visible{
                        outline-color: unset !important;
                    }
                    .newcontractorbtn .slds-button {
                        background-color: #D5493D !important;
                        color: white !important;
                        padding: 10px 20px;
                        border-radius: 10px;
                        border-color: white;
                        justify-content: flex-start;
                        width: 160px;
                    }                    
                    .slds-nav-vertical__item:focus-within:before {
                        box-shadow: unset !important;
                    }
                    .slds-nav-vertical__item:focus:before {
                        box-shadow: unset !important;
                    }
                    .slds-nav-vertical__action:focus {
                        text-decoration: none !important;
                    }
                    lightning-vertical-navigation-item-icon.menuicon lightning-primitive-icon .slds-icon-text-default{
                        fill: black !important;
                    }
                    lightning-vertical-navigation-item-icon.slds-is-active.menuicon lightning-primitive-icon .slds-icon-text-default{
                        fill: white !important;
                    }
                    .slds-modal__container{
                        width: 60%;
                    }
                    .nav_menu lightning-icon {
                        display:none !important;
                    }
                    .nav_menu lightning-vertical-navigation-item-icon a {
                        padding-left: 50px !important;
                    }
                    .nav_menu svg path{
                        fill: black !important;
                    }
                    .nav_menu svg ellipse{
                        fill: black !important;
                    }
                    lightning-vertical-navigation-item-icon.slds-is-active + svg path {
                        fill: white !important;
                    }
                    lightning-vertical-navigation-item-icon.slds-is-active + svg ellipse {
                        fill: white !important;
                    }
                    lightning-vertical-navigation-overflow button{
                        background-color: unset !important;
                    }
                    lightning-vertical-navigation-overflow lightning-primitive-icon{
                        display: none !important;
                    }
                    lightning-vertical-navigation-overflow button .slds-nav-vertical__action-text{
                        display: none !important;
                    }
                    

                `;
                    setTimeout(() => {
                    this.template.querySelector('.overrideStyle').appendChild(style);
                    
                }, 100);
                this.spinner = false;
    }
    
    
    toggleAdditionalItems() {
        this.showAdditionalItems = !this.showAdditionalItems;
    }

    handleSelect(event) {
            const selected = event.detail.name;
            if(this.selectedNav==selected) return;
            this.selectedNav = selected;
            
            console.log('selected:::::',selected);
            
            if (selected === 'dashboard') {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: '/'
                    }
                });
            console.log('after nav mix:::::',selected);
            }

            if (selected === 'contractors') {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: '/contractors'
                    }
                });
            console.log('after nav mix:::::',selected);
            }

            if (selected === 'finance') {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: '/finance'
                    }
                });
            console.log('after nav mix:::::',selected);
            }

            if (selected === 'compliance') {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: '/compliance'
                    }
                });
            console.log('after nav mix:::::',selected);
            }

            if (selected === 'reports') {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: '/reports'
                    }
                });
            console.log('after nav mix:::::',selected);
            }

            if (selected === 'rota') {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: '/rota'
                    }
                });
            console.log('after nav mix:::::',selected);
            }
    }

    openNewContractorModel(){
        this.isNewContractor =true;
    }

    hideModalBox() {  
        this.isNewContractor = false;
    }

    closeModal(){
        this.isNewContractor = false;
    }
      
    handleFinished(event) {
        this.isNewContractor = false;
        console.log('Finished status:', event.detail);
    }

}