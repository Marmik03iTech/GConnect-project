import { LightningElement, track, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import getMultiplePicklistValues from '@salesforce/apex/ConnectAppController.getMultiplePicklistValues';
import createVehicleRecord from '@salesforce/apex/VehicleManageController.createVehicleRecord';



export default class GConnectAddNewVehicle extends LightningElement {

    @api mainContractorId;
    @api depotOptions = [];

    @track isLoading = false;
    @track informationPage =true;
    @track showOffRoadFields = false;
    @track isExpRetDateRequired = false;
    @track isOffRoadLocRequired = false;
    @track isReasonCodeRequired = false;
    @track allDataValid = false;

    @track status_Options = [];
    @track reasonCode_Options = [];

    @track newVehicleDetails = {};

    @wire(getMultiplePicklistValues, {
        objectName: 'Vehicle__c',
        fieldNames: ['Status__c', 'Reason_Code__c']
    })
    wiredPicklistOptions({
        error,
        data
    }) {
        if (data) {
            if (data.Status__c) {
                this.status_Options = data.Status__c.map(value => {
                    return {
                        label: value,
                        value: value
                    };
                });
            }
            if (data.Reason_Code__c) {
                this.reasonCode_Options = data.Reason_Code__c.map(value => {
                    return {
                        label: value,
                        value: value
                    };
                });
            }

        } else if (error) {
            console.error('Error in getting Vehicles Piclist Values:', error);
        }
    }


    connectedCallback(){
        console.log('depotOptions-->', JSON.stringify(this.depotOptions));
        console.log('mainContractorId-->', JSON.stringify(this.mainContractorId));
        
        const style = document.createElement('style');
        style.innerText = `
                    .phoneValid input{
                        padding-left: 35px;
                    }
                    .inputbold lightning-input label, .toggleLabel {
                        font-weight: bold !important;
                        color:var(--color-primary) !important;
                        font-size: 13px !important;
                    } 
                    .inputbold lightning-combobox label {
                        font-weight: bold !important;
                        color:var(--color-primary) !important;
                        font-size: 13px !important;
                    }   
                    .inputbold lightning-datetimepicker legend {
                        font-weight: bold !important;
                        color:var(--color-primary) !important;
                        font-size: 13px !important;
                    }
                    .inputbold lightning-textarea label {
                        font-weight: bold !important;
                        color:var(--color-primary) !important;
                        font-size: 13px !important;
                    }
                    .inputbold lightning-input .slds-form-element__label {
                        font-weight: bold !important;
                        color:var(--color-primary) !important;
                        font-size: 13px !important;
                    }  

                `;

        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 100);
    }

    handleInputChange(event){
        const fieldName = event.target.name;
        let fieldValue;
        if (event.target.type === 'checkbox' || event.target.type === 'toggle') {
            fieldValue = event.target.checked;
        } else {
            fieldValue = event.target.value.trim();
        }

        //  if (fieldName === 'status') {
        //     if(fieldValue == 'Off Road'){
        //         this.showOffRoadFields = true;
        //         this.isExpRetDateRequired = true;
        //         this.isOffRoadLocRequired = true;
        //         this.isReasonCodeRequired = true;
        //     }else{
        //         this.showOffRoadFields = false;
        //         this.isExpRetDateRequired = false;
        //         this.isOffRoadLocRequired = false;
        //         this.isReasonCodeRequired = false;
        //     }
        //  }else 
        if (fieldName === 'expRetDate') {
            const selectedDate = new Date(fieldValue);
            const today = new Date();
            if (selectedDate < today) {
                event.target.setCustomValidity('Only Future Dates are allowed.');
            } else if (selectedDate === '') {
                event.target.setCustomValidity('This field cannot be empty.');
            } else {
                event.target.setCustomValidity('');
            }
            
        }else if (fieldName === 'offRoadLoc') {
            if (!fieldValue || fieldValue.trim() === '') {
                event.target.setCustomValidity('Please add Location');
            } else {
                event.target.setCustomValidity('');
            }
        }else if (fieldName === 'vinNumber') {
            if (!fieldValue || fieldValue.trim() === '') {
                event.target.setCustomValidity('Please add VIN');
            } else {
                event.target.setCustomValidity('');
            }
        }  
        event.target.reportValidity();
        if (!event.target.checkValidity()) {
            event.target.focus();
        }

        this.newVehicleDetails = {
            ...this.newVehicleDetails,
            [fieldName]: fieldValue
        };
    }

    handleSaveVehicle(){
        this.isLoading = true;
        this.checkValidation();
        if (this.allDataValid) {
            console.log('this.newVehicleDetails-->', JSON.stringify(this.newVehicleDetails));
            console.log('this.mainContractorId-->', JSON.stringify(this.mainContractorId));
            createVehicleRecord({
                vehicleDetailsJson: JSON.stringify(this.newVehicleDetails),
                mainContractorId: this.mainContractorId
            })
            .then(result => {
                if (result.error) {
                    this.showErrorToast('While onboarding the vehicle: '+ result.error);
                }else if (result.validError) {
                    this.showWarningToast( result.validError);
                } else {
                    this.showSuccessToast('Vehicle onboard successfully!');
                    this.newVehicleDetails = {};
                    this.dispatchEvent(new CustomEvent('finished'));
                }
            })
            .catch(error => {
                this.showErrorToast('Error while creating Vehicle : ' + error.body.message);
            });
        }
        this.isLoading = false;
    }

    showErrorToast(message) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Error',
            message: message,
            variant: 'error'
        }));
    }

    showWarningToast(message) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Validation',
            message: message,
            variant: 'warning'
        }));
    }

    showSuccessToast(message) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Success',
            message: message,
            variant: 'success'
        }));
    }

    showWarningToast(message) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Warning',
            message: message,
            variant: 'warning'
        }));
    }

    checkValidation() {
        const allInputs = [...this.template.querySelectorAll('lightning-input, lightning-combobox, lightning-textarea')];
        let firstInvalidField = null;

        const allValid = allInputs.reduce((validSoFar, inputField) => {
            inputField.reportValidity();
            const isValid = inputField.checkValidity();
            if (!isValid && !firstInvalidField) {
                firstInvalidField = inputField;
            }
            return validSoFar && isValid;
        }, true);

        if (allValid) {
            this.allDataValid = true;
        } else {
            this.isLoading = false;
            if (firstInvalidField) {
                firstInvalidField.scrollIntoView({ behavior: 'smooth', block: 'center' });
                requestAnimationFrame(() => {
                    firstInvalidField.focus();
                });
            }
        }
    }


}