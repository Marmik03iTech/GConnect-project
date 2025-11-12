import {
    LightningElement,
    api,
    track
} from 'lwc';
import {
    ShowToastEvent
} from 'lightning/platformShowToastEvent';

import ORG_URL from '@salesforce/label/c.MC_Site_URL';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';

import getDriverandMCdata from '@salesforce/apex/IncidentController.getDriverAndMCdata';
import getDeductionLogList from '@salesforce/apex/DeductionController.getDeductionLogList';
import updateDeduction from '@salesforce/apex/DeductionController.updateDeduction';


export default class GConnectDeductionLogs extends LightningElement {

    @api recordId;
    @api contactId;
    @api driverDetails;

    @track ascDscIcon = `${HEADER_ICONS}/HeaderIcons/AscDsc.png`;
    @track fileDownloadIcon = `${HEADER_ICONS}/HeaderIcons/Download.png`;
    @track recordMenuIcon = `${HEADER_ICONS}/HeaderIcons/RecordMenu.png`;
    @track crossIcon = `${HEADER_ICONS}/HeaderIcons/CrossIcon.png`;
    @track viewIcon = `${HEADER_ICONS}/HeaderIcons/viewIcon.png`;
    @track editIcon = `${HEADER_ICONS}/HeaderIcons/editIcon.png`;
    @track deleteIcon = `${HEADER_ICONS}/HeaderIcons/deleteIcon.png`;
    @track documentsIcon = `${HEADER_ICONS}/HeaderIcons/Documents.png`;
    @track orgUrl = ORG_URL;

    @track mainContractorName;
    @track mainContractorId;
    @track accountName;
    @track accountId;
    @track selectedIndex;
    @track selectedDeductionId

    @track selectedRecord = {};

    @track deductionDataList = [];
    @track orginalDeductionDataList = [];

    @track withIncident = false;
    @track openNewDeduction = false;
    @track deductionLogsAvailiable = false;
    @track showEditDeductionModal = false;
    @track showViewDeductiontModal = false;
    @track searchResultNotFound = false;
    @track isLoading = false;
    @track showDeductionPaymentDetail = false;
    @track isStatusEngaged = false;

    @track currentPage = 1;
    @track recordsPerPage = 10;

    @api callFromSiblinggetDedDataList() {
        this.getDeductionDataList();
    }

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
        if (this.recordId != null) {
            getDriverandMCdata({
                    recordId: this.recordId,
                    contactId: this.contactId
                })
                .then(result => {
                    this.mainContractorName = result.MCAccountName;
                    this.mainContractorId = result.MCAccountId;
                    this.accountName = result.AccountName;
                    this.accountId = result.AccountId;
                    this.getDeductionDataList();
                })
                .catch(error => {
                    console.error('Error while getting the Driver and Main Contractor Name :', error);
                });
        }
        document.addEventListener('click', this.handleOutsideClick.bind(this));

    }

    disconnectedCallback() {
        document.removeEventListener('click', this.handleOutsideClick.bind(this));
    }

    // Custom Events ----------------------------------------------- //
    handleNewDeduction() {
        this.openNewDeduction = true;
    }

    handleCloseNewDeduction() {
        this.openNewDeduction = false;
        this.getDeductionDataList();
        this.dispatchEvent(new CustomEvent('triggerparentclose', {
            detail: 'close',
            bubbles: true,
            composed: true
        }));
    }

    handleDeductionSubMenu(event) {
        let seletedDeductionId = event.currentTarget.dataset.selectedId;
        const startIndex = (this.currentPage - 1) * this.recordsPerPage;
        this.selectedIndex = parseInt(startIndex) + parseInt(event.target.dataset.index);
        this.selectedRecord = this.deductionDataList[this.selectedIndex];
        event.stopPropagation();
        this.deductionDataList = this.deductionDataList.map(record => {
            if (record.Id === seletedDeductionId) {
                return {
                    ...record,
                    visibleRecordMenu: !record.visibleRecordMenu
                };
            } else {
                return {
                    ...record,
                    visibleRecordMenu: false
                };
            }
        });
    }



    handleOutsideClick(event) {
        this.deductionDataList = this.deductionDataList.map(record => {
            const dropdownMenuIncident = this.template.querySelector('.dropdownMenuIncident');
            if (record.visibleRecordMenu && (!dropdownMenuIncident || !dropdownMenuIncident.contains(event.target))) {
                return {
                    ...record,
                    visibleRecordMenu: false
                };
            }
            return record;
        });
    }

    handleTableAction(event) {
        if (event.target && event.target.type === 'toggle') {
            this.isLoading = true;
            const columnName = event.currentTarget.name;
            const deductionId = event.currentTarget.dataset.selectedId;
            const startIndex = (this.currentPage - 1) * this.recordsPerPage;
            const currentIndex = parseInt(startIndex) + parseInt(event.currentTarget.dataset.index);
            const isChecked = event.target.checked;
            if (columnName == 'isPause') {
                this.deductionDataList[currentIndex].isPaused = isChecked;
            } else if (columnName == 'isAllOutstanding') {
                this.deductionDataList[currentIndex].deductAllOutstanding = isChecked;
                this.deductionDataList[currentIndex].isPaused = false;
            }

            setTimeout(() => {
                try {
                    updateDeduction({
                            deductionId: deductionId,
                            deductionUpdateData: JSON.stringify(this.deductionDataList[currentIndex])
                        })
                        .then(result => {

                            if (result.error) {
                                console.error('Error while Updating the Deduction ', error);
                                this.showErrorToast('Error while Updating the Deduction: ' + error);
                                return;
                            }
                            if (columnName == 'isPause' && isChecked) {
                                this.showSuccessToast('The deduction has been paused successfully.');
                            } else if (columnName == 'isPause' && !isChecked) {
                                this.showSuccessToast('The deduction has been resumed successfully.');
                            } else if (columnName == 'isAllOutstanding' && isChecked) {
                                this.showSuccessToast('All Outstanding has been activated successfully.');
                            } else if (columnName == 'isAllOutstanding' && !isChecked) {
                                this.showSuccessToast('All Outstanding has been deactived successfully.');
                            } else {
                                this.showSuccessToast('Deduction Updated Succesfully. ');
                            }

                            this.getDeductionDataList();
                            this.isLoading = false;
                        })
                        .catch(e => {
                            this.showErrorToast('Error while updating an Deduction' + e);
                            this.isLoading = false;
                        });
                } catch (error) {
                    console.error('Error in updateDeduction:', error);
                    this.showToast('Error', 'Unexpected error: ' + error.body?.message || error.message, 'error');
                    this.isLoading = false;
                }
            }, 1000);

        } else {
            return;
        }

    }

    handleSearchDeduction(event) {
        const value = event.target.value.toLowerCase();
        let searchName;
        // Update the relevant property based on the name of the input field
        if (event.target.name === 'SearchName') {
            searchName = value;
        }
        this.deductionDataList = this.orginalDeductionDataList.filter(record => {
            const nameMatch = !searchName || record.Name.toLowerCase().includes(searchName);
            return nameMatch;
        });

        //  Reset pagination to first page so results are shown correctly
        this.currentPage = 1;
        this.searchResultNotFound = (searchName && this.deductionDataList.length === 0);

    }

    handleViewEditDeductionClick(event) {
        const actionType = event.currentTarget.dataset.actionType;
        const selectedId = event.currentTarget.dataset.selectedId;
        this.selectedDeductionId = selectedId;
        if (actionType === 'view') {
            this.showViewDeductiontModal = true;
            this.showEditDeductionModal = false;
        }
        if (actionType === 'edit') {
            this.showViewDeductiontModal = false;
            this.showEditDeductionModal = true;
        }
    }

    handleCloseDeductionViewEdit() {
        this.getDeductionDataList();
        this.showViewDeductiontModal = false;
        this.showEditDeductionModal = false;
    }

    handlePaymentPlan(event) {
        const selectedId = event.currentTarget.dataset.selectedId;
        this.selectedDeductionId = selectedId;
        const startIndex = (this.currentPage - 1) * this.recordsPerPage;
        this.selectedIndex = parseInt(startIndex) + parseInt(event.currentTarget.dataset.index);
        this.selectedRecord = this.deductionDataList[this.selectedIndex];
        this.showDeductionPaymentDetail = true;
    }

    handleClosePaymentView() {
        this.showDeductionPaymentDetail = false;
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
    getDeductionDataList() {
        if (this.accountId != null && this.mainContractorId != null) {
            getDeductionLogList({
                    accountId: this.accountId,
                    mcAccountId: this.mainContractorId
                })
                .then(result => {
                    if (result != null && result.length != 0) {
                        this.deductionDataList = result;
                        this.orginalDeductionDataList = [...this.deductionDataList];
                        this.deductionLogsAvailiable = true;
                        this.deductionDataList.forEach((item) => {
                            item.visibleRecordMenu = false;
                            if (item.Incident__c != null || item.Incident__c != undefined) {
                                item.IncidentName = item.Incident__r.Name;
                            } else {
                                item.IncidentName = '-';
                            }
                            item.isVatApply = item.Is_VAT_Applicable__c ? 'Yes' : 'No';
                            item.frmtDedAmount = this.formatAmount(item.Deduction_Amount__c);
                            item.frmtTotalAmount = this.formatAmount(item.Total_Amount__c);
                            item.frmtBalanceAmount = this.formatAmount(item.Balance_After_Payment__c);
                            item.DateofDeduction = this.formatDate(item.Date_of_Deduction__c, true);
                           // item.DateofInsident = this.Date(item.Date_of_Deduction__c, false);
                            //  New: Incident Date
                            if ( item.Incident_Date__c ) {
                                item.IncidentDate = this.formatDate(item.Incident_Date__c , false);
                            } else {
                                item.IncidentDate = '-';
                            }
                            item.RequestedDate = this.formatDate(item.CreatedDate, false);
                            if (item.Status__c == 'Cleared') {
                                item.isAllOutstandingDisabled = true;
                                item.isPausedDisabled = true;
                            } else if (item.Deduct_All_Outstanding__c == true && item.Status__c != 'Cleared') {
                                item.Pause__c = false;
                                item.isPausedDisabled = true;
                            } else if (item.Pause__c == true && item.Status__c != 'Cleared') {
                                item.Deduct_All_Outstanding__c = false;
                            } else {
                                item.isAllOutstandingDisabled = false;
                                item.isPausedDisabled = false;
                            }
                        });
                    } else {
                        this.deductionLogsAvailiable = false;
                        this.deductionDataList = [];
                    }
                }).catch(error => {
                    console.error('Error while Fetching Deduction Data', error);
                    this.showErrorToast('Error while Fetching Deduction Data: ' + error);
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

    formatAmount(amount) {
        if (amount == null || isNaN(amount)) {
            return '0.00';
        }
        return parseFloat(amount).toFixed(2);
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

    // Pagonation Methods Start --//

    get totalPages() {
        return Math.ceil(this.deductionDataList.length / this.recordsPerPage);
    }

    get paginatedData() {
        const startIndex = (this.currentPage - 1) * this.recordsPerPage;
        const endIndex = startIndex + this.recordsPerPage;
        return this.deductionDataList.slice(startIndex, endIndex);
    }

    get disableNextButton() {
        return this.currentPage === this.totalPages;
    }

    get disablePreviousButton() {
        return this.currentPage === 1;
    }

    // Pagonation Methods End --//
    handleAscDscClick(event) {
        const fieldName = event.currentTarget.dataset.field;
        let sortedData = [...this.deductionDataList];

        // Toggle between ascending and descending
        const isAscending = this.isAscending;
        this.isAscending = !this.isAscending;

        sortedData.sort((a, b) => {
            let fieldA = a[fieldName];
            let fieldB = b[fieldName];

            // Handle relationship fields safely
            if (fieldName === 'End_User__c' && a.End_User__r && b.End_User__r) {
                fieldA = a.End_User__r.Name;
                fieldB = b.End_User__r.Name;
            }

            if (fieldName === 'Depot__c' && a.Depot__c && b.Depot__c) {
                fieldA = a.Depot__c;
                fieldB = b.Depot__c;
            }

            if (typeof fieldA === 'string') {
                fieldA = fieldA ? fieldA.toUpperCase() : '';
                fieldB = fieldB ? fieldB.toUpperCase() : '';
            }

            if (fieldA < fieldB) {
                return isAscending ? -1 : 1;
            } else if (fieldA > fieldB) {
                return isAscending ? 1 : -1;
            } else {
                return 0;
            }
        });

        this.deductionDataList = sortedData;
    }


}