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

import createDriverAvailability from '@salesforce/apex/DriverAvailabilityController.createDriverAvailability';

export default class GConnectCreateUnavailability extends LightningElement {

    @api driverId;
    @api mainContractorId;
    @api contractorId;
    
    @track crossIcon = `${HEADER_ICONS}/HeaderIcons/CrossIcon.png`;
    @track isInputModalOpen = true;
    @track allDataValid = false;
    @track isFooterDisable = true;
    @track status_options = [];
    @track inputDetails = {};
    @track isLoading = false;

     // Wired Methods ----------------------------------------------- //
        @wire(getMultiplePicklistValues, {
            objectName: 'Driver_Availability__c',
            fieldNames: ['Status__c']
        })
        wiredPicklistOptions({
            error,
            data
        }) {
            if (data) {
                if (data.Status__c) {
                    this.status_options = data.Status__c.map(value => {
                        return {
                            label: value,
                            value: value
                        };
                    });
    
                }
            } else if (error) {
                console.error('Error in getting Picklist Values:', error);
            }
        }

    // Life Cycle Methods ----------------------------------------------- //
    connectedCallback() {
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
    }    

    // Custom Events ----------------------------------------------- // 

    handleCloseModal(event) {
        this.isInputModalOpen = false;
        const closeEvent = new CustomEvent('callclosemethod', {
            detail: 'close',
            bubbles: true,
            composed: true
        })
        this.dispatchEvent(closeEvent);
    }

    handleInputChange(event) {
        const fieldName = event.target.name;
        const fieldValue = event.target.value; // keep raw value
        const today = new Date();
        today.setHours(0, 0, 0, 0);

        // Clear previous validity
        event.target.setCustomValidity('');

        if (fieldName === 'fromDate') {
            const selectedDate = new Date(fieldValue);
            if (selectedDate === '') {
                event.target.setCustomValidity('From Date be empty.');
            } else if (selectedDate < today) {
                event.target.setCustomValidity('From Date cannot be in the past.');
            }else {
                event.target.setCustomValidity('');
            }
        }else if (fieldName === 'toDate') {
            const selectedDate = new Date(fieldValue);
            const fromDateValue = this.inputDetails?.fromDate;
            const fromDate = fromDateValue ? new Date(fromDateValue) : null;

            if (selectedDate === '') {
                event.target.setCustomValidity('To Date cannot be empty.');
            } else if (fromDate && selectedDate < fromDate) {
                event.target.setCustomValidity('To Date cannot be earlier than From Date.');
            }else {
                event.target.setCustomValidity('');
            }
        }else if(fieldName == 'reason' && ( fieldValue === '' || fieldValue == null)){
            event.target.setCustomValidity('Please enter reason');
        }else if(fieldName == 'status' && ( fieldValue === '' || fieldValue == null)){
            event.target.setCustomValidity('Please select status');
        }  
        event.target.reportValidity();
        if (!event.target.checkValidity()) {
            event.target.focus();
        }

        event.target.reportValidity(); // show error if any

        // Update inputDetails with current value
        this.inputDetails = {
            ...this.inputDetails,
            [fieldName]: fieldValue
        };
    }

    handleSave(event) {
        this.isLoading = true;
        
        this.checkValidation();
        if (this.allDataValid) {
            createDriverAvailability({
                    mainContractorId: this.mainContractorId,
                    drvAvailabilityJson: JSON.stringify(this.inputDetails),
                    accountId: this.driverId,
                    contractorId: this.contractorId
                })
                .then(result => {
                    if (result.error) {
                        this.showErrorToast('Error : ' + result.error);
                        this.isFooterDisable = false;
                        this.isLoading = false;
                        return;
                    }
                    this.isLoading = false;
                    this.insertedDedId = result.recordId;
                    this.insertedDedName = result.recordName;
                    this.showSuccessToast(result.message);
                    this.handleCloseModal(event);
                })
                .catch(error => {
                    console.error('Error while Creating an Availability-->', error);
                    this.showErrorToast('Error while creating an Availability' + error);
                    this.isFooterDisable = false;
                    this.isLoading = false;
                })
                .finally(() => {
                    this.isFooterDisable = false;
                });

        } else {
            this.isLoading = false;
        }
    }

    // Custom Methods ----------------------------------------------- //
    checkValidation() {
        const allInputs = [...this.template.querySelectorAll('lightning-input, lightning-combobox, lightning-textarea')];
        let firstInvalidField = null;

        // Step 1: Check all field-level validity
        const allValid = allInputs.reduce((validSoFar, inputField) => {
            inputField.reportValidity();
            const isValid = inputField.checkValidity();
            if (!isValid && !firstInvalidField) {
                firstInvalidField = inputField;
            }
            return validSoFar && isValid;
        }, true);

        // Step 2: Custom date validation
        let customDateValid = true;
        const { fromDate, toDate } = this.inputDetails || {};

        if (fromDate && toDate) {
            const from = new Date(fromDate);
            const to = new Date(toDate);

            if (to < from) {
                customDateValid = false;
                // Show toast message instead of inline error
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Invalid Date Range',
                        message: 'To Date cannot be earlier than From Date.',
                        variant: 'error'
                    })
                );
            }
        }

        // Step 3: Final result
        if (allValid && customDateValid) {
            this.allDataValid = true;
            this.isFooterDisable = false;
        } else {
            this.isLoading = false;
            this.isFooterDisable = true;
            if (firstInvalidField) {
                firstInvalidField.scrollIntoView({ behavior: 'smooth', block: 'center' });
                requestAnimationFrame(() => {
                    firstInvalidField.focus();
                });
            }
        }
    }

    formatDate(date, withTime) {
            if (date == null || date == undefined) {
                return '-';
            }
            if (withTime) {
                return new Date(date).toLocaleString('en-GB', {
                    timeZone: 'Europe/London',
                    year: 'numeric',
                    month: '2-digit',
                    day: '2-digit',
                    hour: '2-digit',
                    minute: '2-digit',
                    hour12: false
                });
            } else {
                return new Date(date).toLocaleString('en-GB', {
                    timeZone: 'Europe/London',
                    year: 'numeric',
                    month: '2-digit',
                    day: '2-digit',
                    hour12: false
                });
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