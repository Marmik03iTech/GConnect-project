import {
    LightningElement,
    api,
    track
} from 'lwc';
import {
    ShowToastEvent
} from 'lightning/platformShowToastEvent';

import ORG_URL from '@salesforce/label/c.MC_Site_URL';

import getDriverAvailabilityList from '@salesforce/apex/DriverAvailabilityController.getDriverAvailabilityList';
import checkDriverAvailability from '@salesforce/apex/DriverAvailabilityController.checkDriverAvailability';
import deleteDriverAvailability from '@salesforce/apex/DriverAvailabilityController.deleteDriverAvailability';

export default class GConnectDriverAvailability extends LightningElement {

    @api recordId;
    @api contactId;
    @api driverDetails;

    @track orgUrl = ORG_URL;

    @track currentPage = 1;
    @track recordsPerPage = 10;

    @track selectedIndex;
    @track selectedDeductionId

    @track selectedRecord = {};

    @track availabilityDataList = [];
    @track orginalAvailabilityDataList = [];

    @track searchResultNotFound = false;
    @track isLoading = false;
    @track availabilityLogsAvailiable = false;
    @track openCreateModal = false;

    @track error = undefined;
    @track driverStatus;
    @track reason;
    @track isAvailable = false;

    // Life Cycle Methods ----------------------------------------------- //
    connectedCallback() {
        const style = document.createElement('style');
        style.innerText = `
                    .toggleButton .slds-checkbox_off, .toggleButton .slds-checkbox_on{
                        display:none !important;
                    }
                    .toggleButton[checked] .slds-checkbox_faux{
                        background-color: var(--color-page-next-button-bg) !important;
                        border: 1px solid var(--color-page-next-button-bg) !important;
                    }
            `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 100);
        
        
        this.isLoading = true;
        this.loadDriverAvailability();
        this.checkAvailability();
    }


    // Custom Events ----------------------------------------------- //

    handleApplyUnavaliability(){
        this.openCreateModal = true;
    }

    handleCloseOpenModal() {
        this.isLoading = true;
        this.openCreateModal = false;
        this.loadDriverAvailability();
        this.checkAvailability();
        this.dispatchEvent(new CustomEvent('triggerparentclose', {
            detail: 'close',
            bubbles: true,
            composed: true
        }));
    }

    // handleDelete(event){
    //     this.isLoading = true;
    //     let selectedId = event.currentTarget.dataset.id;
        
    //     console.log('selectedId-->', selectedId);
        
    //     deleteDriverAvailability({ contractorId: this.recordId, driverId: this.driverDetails.Id, 
    //                                 availabilityId: selectedId, mainContractorId: this.driverDetails.Main_Contractor__c })
    //     .then(result => {
    //             if (result.error) {
    //                 this.isLoading = false;
    //                 this.showErrorToast(result.error);
    //             } else {
    //                 this.showSuccessToast(result.message);
    //                 this.loadDriverAvailability();
    //             }
    //         })
    //         .catch(error => {
    //             console.error('Error deleting driver availability: ', error);
    //             this.showErrorToast('Error', error.body ? error.body.message : error.message, 'error');
    //         });
    // }
    handleDelete(event) {
        this.isLoading = true;
        const selectedId = event.currentTarget.dataset.id;

        deleteDriverAvailability({
            contractorId: this.recordId,
            driverId: this.driverDetails.Id,
            availabilityId: selectedId,
            mainContractorId: this.driverDetails.Main_Contractor__c
        })
        .then(result => {
            if (result.error) {
                this.showErrorToast(result.error);
            } else {
                this.showSuccessToast(result.message);

                // --- Remove record locally so UI updates immediately ---
                this.availabilityDataList = this.availabilityDataList.filter(
                    item => item.Id !== selectedId
                );

                // Update original array if needed
                this.orginalAvailabilityDataList = [...this.availabilityDataList];

                // If no records left, show no data message
                if (this.availabilityDataList.length === 0) {
                    this.availabilityLogsAvailiable = false;
                }

                // Adjust current page if necessary
                const totalPages = Math.ceil(this.availabilityDataList.length / this.recordsPerPage);
                if (this.currentPage > totalPages) {
                    this.currentPage = totalPages || 1;
                }

            }
        })
        .catch(error => {
            console.error('Error deleting driver availability: ', error);
            this.showErrorToast('Error', error.body ? error.body.message : error.message, 'error');
        })
        .finally(() => {
            this.isLoading = false;
        });
    }



    // Custom Methods ----------------------------------------------- //

    checkAvailability() {
        let today = new Date().toISOString().split('T')[0]; // yyyy-mm-dd format
        
        checkDriverAvailability({ 
            mainContractorId: this.driverDetails.Main_Contractor__c,
            driverAccountId: this.driverDetails.Id , 
            currentDate: today,
            contractorId: this.recordId 
        })
        .then(result => {
            console.log('result-->', result);
            
            this.driverStatus = result.driverStatus;
            this.reason = result.reason;
            this.isAvailable = (this.driverStatus === 'Available');
        })
        .catch(error => {
            console.error('Error fetching driver availability: ', error);
            this.isAvailable = false;
        });
    }

    loadDriverAvailability() {
        getDriverAvailabilityList({ contractorId: this.recordId, accountId: this.driverDetails.Id, mainContractorId: this.driverDetails.Main_Contractor__c })
            .then(result => {
                if (result != null && result.length != 0) {
                    this.availabilityDataList = result;
                    this.error = undefined;
                    this.orginalAvailabilityDataList = [...this.availabilityDataList];
                    this.availabilityLogsAvailiable = true;
                    let today = new Date();
                    let todayStr = today.toISOString().split('T')[0];
                    this.availabilityDataList.forEach((item) => {
                        
                            item.fromDateFrmt = this.formatDate(item.From_Date__c, false);
                            item.toDateFrmt = this.formatDate(item.To_Date__c, false);

                            if (item.From_Date__c >= todayStr && item.To_Date__c >= todayStr) {
                                item.actionEnabled = true;
                            } else {
                                item.actionEnabled = false;
                            }
                    });
                }
            })
            .catch(error => {
                this.error = error;
                this.availabilityLogsAvailiable = false;
                this.availabilityDataList = [];
            });
        this.isLoading = false;    
    }

    // Pagonation Methods Start --//
    handleNextPage() {
        if (this.currentPage < this.totalPages) {
            this.currentPage = this.currentPage + 1;
        }
    }

    handlePreviousPage() {
        if (this.currentPage > 1) {
            this.currentPage = this.currentPage - 1;
        }
    }

    handleOnchangeInput(event) {
        const inputPage = Number(event.target.value);
        if (event.key === 'Enter') {
            if (inputPage >= 1 && inputPage <= this.totalPages) {
                this.currentPage = inputPage; // Navigate to the entered page
            } else {
                event.target.value = this.currentPage;
            }
        }
    }
    // Pagonation Methods End --//


    // Custom Methods ----------------------------------------------- //

    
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

    // Pagonation Methods Start --//

    get totalPages() {
        return Math.ceil(this.availabilityDataList.length / this.recordsPerPage);
    }

    get paginatedData() {
        const startIndex = (this.currentPage - 1) * this.recordsPerPage;
        const endIndex = startIndex + this.recordsPerPage;
        return this.availabilityDataList.slice(startIndex, endIndex);
    }

    get disableNextButton() {
        return this.currentPage === this.totalPages;
    }

    get disablePreviousButton() {
        return this.currentPage === 1;
    }

    // Pagonation Methods End --//

}