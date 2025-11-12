import {
    LightningElement,
    api,
    track,
    wire
} from 'lwc';
import {
    ShowToastEvent
} from 'lightning/platformShowToastEvent';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';

import getMultiplePicklistValues from '@salesforce/apex/ConnectAppController.getMultiplePicklistValues';
import updateVehicle from '@salesforce/apex/VehicleManageController.updateVehicle';
import updateOffOnBoardVehicle from '@salesforce/apex/VehicleManageController.updateOffOnBoardVehicle';

export default class GConnectViewEditVehicle extends LightningElement {

    @api recordId;
    @api vehicleData;
    @api mainContractorId;
    @api depotOptions = [];
    @api isOffboardProcess = false;

    @track crossIcon = `${HEADER_ICONS}/HeaderIcons/CrossIcon.png`;

    
    @track status_Options = [];
    @track reasonCode_Options = [];

    @track updateVehicleDetails = {};

    @track isLoading = false;
    @track showOffRoadFields = false;
    @track isExpRetDateRequired = false;
    @track isOffRoadLocRequired = false;
    @track isReasonCodeRequired = false;
    @track allDataValid = false;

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
        this.isLoading = true;
        console.log('this.vehicleData-->', JSON.stringify(this.vehicleData));
        console.log('this.recordId-->', JSON.stringify(this.recordId));
        console.log('this.mainContractorId-->', JSON.stringify(this.mainContractorId));
        const style = document.createElement('style');
        style.innerText = `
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

         if(this.vehicleData.Fleet_Status__c == 'Unavailable' || this.isOffboardProcess){
            this.showOffRoadFields = true;
            this.isExpRetDateRequired = true;
            this.isOffRoadLocRequired = true;
            this.isReasonCodeRequired = true;
        }else{
            this.showOffRoadFields = false;
            this.isExpRetDateRequired = false;
            this.isOffRoadLocRequired = false;
            this.isReasonCodeRequired = false;
        }
        this.isLoading =false;
    }

    handleCloseModal(event) {
        const closeEvent = new CustomEvent('callclosevieweditmethod', {
            detail: 'close'
        })
        this.dispatchEvent(closeEvent);
    }


    handleInputChange(event){
        const fieldName = event.target.name;
        let fieldValue;
        if (event.target.type === 'checkbox' || event.target.type === 'toggle') {
            fieldValue = event.target.checked;
        } else {
            fieldValue = event.target.value;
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

        this.updateVehicleDetails = {
            ...this.updateVehicleDetails,
            [fieldName]: fieldValue
        };
        console.log('Updated Vehicle Details:', JSON.stringify(this.updateVehicleDetails));
    }


    handleUpdateVehicle(event) {
        this.isLoading = true;
        this.checkValidation();
        if (this.allDataValid) {
            console.log('this.updateVehicleDetails-->', JSON.stringify(this.updateVehicleDetails));
            console.log('this.isOffboardProcess-->', JSON.stringify(this.isOffboardProcess));
            if(this.isOffboardProcess){
                console.log('this.mainContractorId-->', JSON.stringify(this.mainContractorId));

                updateOffOnBoardVehicle({ 
                    recordId: this.recordId, 
                    mainContractorId: this.mainContractorId,
                    currentStatus: 'Available',
                    vehicleDetailsJson: JSON.stringify(this.updateVehicleDetails),
                })
                .then(result => {
                    if(result === 'SUCCESS'){
                        console.log('Inside result-->', JSON.stringify(result));
                        
                        this.showSuccessToast('Vehicle off-boarded successfully.');
                        this.isLoading = false;
                        this.handleCloseModal(event);
                    } else {
                        this.showErrorToast('Error : '+ result);
                    }
                })
                .catch(error => {
                    this.showErrorToast('Error while Off-board the vehicle: '+ error.body?.message || error.message);
                })
            } 
            else{
                updateVehicle({
                    recordId: this.recordId,
                    vehicleDetailsJson: JSON.stringify(this.updateVehicleDetails),
                    mainContractorId: this.mainContractorId   
                })
                .then(result => {
                    if(result === 'SUCCESS') {
                        this.showSuccessToast('Vehicle updated successfully!');
                        this.isLoading = false;
                        this.handleCloseModal(event);
                    } else {
                        this.showErrorToast('Error while update the Vehicle :'+result);
                    }
                })
                .catch(error => {
                    this.showErrorToast('Error while update the Vehicle :'+ error.body.message);
                })
            }
        }
        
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

    showErrorToast(message) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Error',
            message: message,
            variant: 'error'
        }));
    }

    showSuccessToast(message) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Success',
            message: message,
            variant: 'success'
        }));
    }

}