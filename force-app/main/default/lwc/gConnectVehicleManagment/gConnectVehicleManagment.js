import { LightningElement, api, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import USER_ID from "@salesforce/user/Id";
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';

import getEndUserMCDepotDetails from '@salesforce/apex/AccountMainContractorController.getEndUserMCDepotDetails';
import getDSPfromUserId from '@salesforce/apex/VehicleManageController.getDSPfromUserId';
import getVehicleDetails from '@salesforce/apex/VehicleManageController.getVehicleDetails';
import updateOffOnBoardVehicle from '@salesforce/apex/VehicleManageController.updateOffOnBoardVehicle';
import getMultiplePicklistValues from '@salesforce/apex/ConnectAppController.getMultiplePicklistValues';



export default class GConnectVehicleManagment extends  NavigationMixin(LightningElement) {

    @api recordId;

    @track vehicleData = [];
    @track originalVehicleData = [];
    @track depotOptions = [];
    @track status_Options = [];

    @track selectedTabLabel = 'Vehicle Details';

    @track isLoading = false;
    @track isVehicleDetailsActive =  true;
    @track noRecordFound = false;
    @track isAddVehicleModalOpen = false;
    @track isAscending = true;
    @track openOffboardConfirmation = false;
    @track openOnboardConfirmation = false;
    @track showEditVehicleModal = false;
    @track openVehicleHistoryModal = false;

    @track currentPage = 1;
    @track recordsPerPage = 25;

    @track mainContractorId;
    @track contactId;
    @track selectedId;
    @track currentStatus;
    @track selectedValueDepot;
    @track selectedValueStatus;
    @track searchName;
    @track filteredEndUser;
    @track filteredStatus;

    @track selectedVehicleData = {};

    @track ascDscIcon = `${HEADER_ICONS}/HeaderIcons/AscDsc.png`;
    @track recordMenuIcon = `${HEADER_ICONS}/HeaderIcons/RecordMenu.png`;
    @track editIcon = `${HEADER_ICONS}/HeaderIcons/Edit.png`;

    @track tabs = [
        { id: 1, label: "Vehicle Details", isActive: true }
    ]

    get totalPages() {
        return Math.ceil(this.vehicleData.length / this.recordsPerPage);
    }

    get paginatedData() {
        const startIndex = (this.currentPage - 1) * this.recordsPerPage;
        const endIndex = startIndex + this.recordsPerPage;
        return this.vehicleData.slice(startIndex, endIndex); 
    }

    get disableNextButton() {
        return this.currentPage === this.totalPages;
    }

    get disablePreviousButton() {
        return this.currentPage === 1;
    }


    @wire(getMultiplePicklistValues, {
            objectName: 'Vehicle__c',
            fieldNames: ['Status__c', 'Fleet_Status__c']
        })
        wiredPicklistOptions({
            error,
            data
        }) {
            if (data) {
                if (data.Status__c) {
                    this.status_Options = [
                        { label: 'None', value: '' }, 
                        ...data.Fleet_Status__c.map(value => ({
                            label: value,
                            value: value
                        }))
                    ];
                }
    
            } else if (error) {
                console.error('Error in getting Vehicles Piclist Values:', error);
            }
        }

    handleNextPage() {
        if (this.currentPage < this.totalPages) {
            this.currentPage = this.currentPage + 1 ;
        }
    }

    handlePreviousPage() {
        if (this.currentPage > 1) {
            this.currentPage = this.currentPage - 1;
        }
    }

    handleOnchangeInput(event){
        const inputPage = Number(event.target.value);
        

        // Check if the "Enter" key was pressed
        if (event.key === 'Enter') {
            if (inputPage >= 1 && inputPage <= this.totalPages) {
                this.currentPage = inputPage; // Navigate to the entered page
            } else {
                // Optionally, reset the input or show an error if the page number is invalid
                event.target.value = this.currentPage;
            }
        }
    }


    // Life Cycle Events --------------------------------------------------------------------''
    connectedCallback(){
        this.isLoading = true;
        this.selectedTabLabel = 'Vehicle Details';
        
        const style = document.createElement('style');
        style.innerText = `
                
                .slds-modal__container {
                    box-shadow: unset !important;
                }

                .dialogueHeader {
                    border-bottom-style: none !important;
                    border-top-left-radius: 15px !important;
                    border-top-right-radius: 15px !important;
                }

                .dialogueFooter {
                    border-top-style: none !important;
                    border-bottom-left-radius: 15px !important;
                    border-bottom-right-radius: 15px !important;
                }

                .citizenship-status .slds-grid.slds-wrap{
                    margin-top:1px !important;
                }

                .right-to-work-modal .slds-modal__container{
                    max-width: 45rem !important; 
                    box-shadow: unset !important;
                } 
                .file-upload-modal .slds-modal__container{
                    max-width: 28rem !important; 
                    box-shadow: unset !important;
                } 
                .confirmModal .slds-modal__container{
                    box-shadow: unset !important;
                }
                .expiryDate-edit label{
                    display: none !important;
                }
                .licenseExpiryDate-edit label{
                    display: none !important;
                }
                .fileBtn button{
                    border: 1px solid var(--color-Active-button-bg) !important;
                    background-color: var(--color-Active-button-bg) !important;
                    color:var(--color-Active-button-font) !important;
                }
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
        }, 10);
        getDSPfromUserId({ userId: USER_ID })
        .then(result => {
            if (result) {
                 
                this.mainContractorId = result.MCAccountId;
                this.contactId = result.ContactId;
                console.log('this.contactId-->', JSON.stringify(this.contactId));
                getEndUserMCDepotDetails({ contactId: this.contactId })
                .then((result) => {
                    let parsedResultForDepot = JSON.parse(result);

                    this.depotOptions = [{ label: 'None', value: '' },
                    ...Array.from(parsedResultForDepot).map(item =>
                    ({
                        label: item.Name,
                        value: item.Id
                    }))
                    ];
                })
                .catch((error) => {
                    console.error('Error:', error);
                });

                this.fetchVehicleDetails();
                
            }else{
                //ShowErrorToast
            }
            this.isLoading = false;
        });
        document.addEventListener('click', this.handleOutsideClick.bind(this));

    }

    renderedCallback() {
        
        const element = this.template.querySelector('[data-tab="' + this.selectedTabLabel + '"]');
        if (element) {
            element.classList.add('selectedTab');
        } else {
            console.log('Element not found');
        }
    }


    // Custom Events ----------------------------------------------- //

    handleTabClick(event) {
        this.selectedTabLabel = event.target.dataset.tab;
        this.tabs.forEach(tab => {
            this.isActive = tab.label === this.selectedTabLabel;
        });

        const tabItems = this.template.querySelectorAll('.tab');
        tabItems.forEach(item => item.classList.remove('selectedTab'));
        event.currentTarget.classList.add('selectedTab');

        if (this.selectedTabLabel === 'Vehicle Details') {
            this.isVehicleDetailsActive = true;
        }
    }

    handleAddVehicle(){
        this.isAddVehicleModalOpen = true;
    }

    handleClose(){
        this.isLoading = true;
        this.openOffboardConfirmation = false;
        this.openOnboardConfirmation = false;
        this.isAddVehicleModalOpen = false;
        this.openVehicleHistoryModal = false;
        this.fetchVehicleDetails();
        this.isLoading = false;
    }

    handleAscDscClick(event) {
        const fieldName = event.currentTarget.dataset.field;
        let sortedData = [...this.vehicleData];

        // Toggle between ascending and descending
        const isAscending = this.isAscending;
        this.isAscending = !this.isAscending; // Toggle the state for future sorting

        sortedData.sort((a, b) => {
            let fieldA = a[fieldName];
            let fieldB = b[fieldName];

            if (typeof fieldA === 'string') {
                fieldA = fieldA ? fieldA.toUpperCase() : ''; // Handle case-insensitive sorting for strings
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

        this.vehicleData = sortedData;
    }

    // handleViewHistory(event){
    //     this.selectedId = event.target.dataset.selectedId;
    //     this.selectedVehicleData = this.vehicleData.find(item => {
    //         const matchRecord = !this.selectedId || item.Id.includes(this.selectedId);
    //         return  matchRecord 
    //     });
        
    //     this.openVehicleHistoryModal = true;
    // }
    handleViewHistory(event) {
        const selectedId = event.target.dataset.selectedId;
        const actionLabel = event.target.innerText.trim(); // View History or Depot History
        const selectedVehicle = this.vehicleData.find(item => item.Id === selectedId);

        this.selectedId = selectedId;
        this.selectedVehicleData = selectedVehicle;
        this.historyType = actionLabel === 'Depot History' ? 'depot' : 'vehicle';
        this.openVehicleHistoryModal = true;
    }


    onchangeFilter(event) {
        // const value = event.target.value;
        let value = event.target.value ? event.target.value.trim() : ''; 
        if (event.target.name === 'SearchName') {
            this.searchName = value;
        } else if (event.target.name === 'selectDepot') {
            this.filteredEndUser = value;
            this.selectedValueDepot = value.toLowerCase();
        } else if (event.target.name === 'selectStatus') {
            this.filteredStatus = value;
            this.selectedValueStatus = value.toLowerCase();
        } 
        // Filter the data based on all selected criteria
        this.vehicleData = this.originalVehicleData.filter(item => {
            // const nameMatch = !this.searchName || item.VIN__c.includes(this.searchName);
            const vin = item.VIN__c ? item.VIN__c.toLowerCase() : '';
            const search = this.searchName ? this.searchName.toLowerCase() : '';

            const nameMatch = !search || vin.includes(search);
            const depotMatch = !this.selectedValueDepot || item.Depot_Location__c.toLowerCase().includes(this.selectedValueDepot);
            const statusMatch = !this.selectedValueStatus || item.Fleet_Status__c.toLowerCase() === this.selectedValueStatus?.toLowerCase();
            return  nameMatch && depotMatch && statusMatch
        });
        this.noRecordFound = this.vehicleData.length === 0;
        this.currentPage = 1;
    }

    handleRecordMenuClick(event) {
        let selectedId = event.target.dataset.selectedId;
        event.stopPropagation();
        this.vehicleData = this.vehicleData.map(contractor => {
            if (contractor.Id === selectedId) {
                return { ...contractor, visibleRecordMenu: !contractor.visibleRecordMenu };
            } else {
                return { ...contractor, visibleRecordMenu: false }; 
            }
        });
    }

    handleOutsideClick(event) {

        this.vehicleData = this.vehicleData.map(contractor => {
            const dropdownMenu = this.template.querySelector('.dropdownMenu');

            if (contractor.visibleRecordMenu && (!dropdownMenu || !dropdownMenu.contains(event.target))) {
                return { ...contractor, visibleRecordMenu: false };
            }
            return contractor;
        });
    }

    handleStatusChange(event){
        this.selectedId = event.target.dataset.selectedId;
        this.currentStatus = event.target.dataset.currentStatus;
        this.selectedVehicleData = this.vehicleData.find(item => {
            const matchRecord = !this.selectedId || item.Id.includes(this.selectedId);
            return  matchRecord 
        });
        if(this.currentStatus != 'Unavailable'){
            this.openOffboardConfirmation = true;
            this.openOnboardConfirmation = false;
        } else {
            this.openOffboardConfirmation = false;
            this.openOnboardConfirmation = true;
        }
    }

    handleOnBoardConfirm(event){
        this.isLoading = true;
        updateOffOnBoardVehicle({ 
            recordId: this.selectedId, 
            mainContractorId: this.mainContractorId,
            currentStatus: this.currentStatus
        })
        .then(result => {
            if(result === 'SUCCESS'){
                this.fetchVehicleDetails();
                this.openOnboardConfirmation = false;
                this.showSuccessToast('Vehicle on-boarded successfully.');
            } else {
                this.showErrorToast('Error : '+ result);
            }
        })
        .catch(error => {
            this.showErrorToast('Error while Off-board the vehicle: '+ error.body?.message || error.message);
        })
        .finally(() => {
            this.isLoading = false;
            this.selectedId = null;
            this.currentStatus = null;
            this.openOffboardConfirmation = false;
        });
    }

    handleCloseEditVehicle(){
        this.showEditVehicleModal = false;
        this.openOffboardConfirmation = false;
        this.openVehicleHistoryModal = false;
        this.fetchVehicleDetails();
    }

    handleEditvehicleMenu(event){
        this.showEditVehicleModal = true;
        this.selectedId = event.target.dataset.selectedId;

        this.selectedVehicleData = this.vehicleData.find(item => {
            const matchRecord = !this.selectedId || item.Id.includes(this.selectedId);
            return  matchRecord 
        });

    }


    // Custom Methods ----------------------------------------------- //

    // fetchVehicleDetails(){
    //     getVehicleDetails({ mainContractorId: this.mainContractorId })
    //         .then(result => {
    //             console.log('result-->',result.length);

    //             if (result && result.length > 0 && result !== undefined && result !== null) {
    //                 this.vehicleData = result;
    //                 this.originalVehicleData = [...result]; 
    //                 this.noRecordFound = false;
    //                 this.vehicleData.forEach((item) => {
    //                     item.frmtOnboardDate = this.formatDate(item.Onboarded_Date__c, false);
    //                     item.frmtOffboardDate = this.formatDate(item.Offboarded_Date__c, false);
    //                     item.visibleRecordMenu = false;
    //                     if(item.Fleet_Status__c === 'Unavailable' ){
    //                         item.enableOnBoardMenu = true;
    //                         item.enableOffBoardMenu = false;
    //                     }else{
    //                         item.enableOffBoardMenu = true;
    //                         item.enableOnBoardMenu = false;
    //                     }
    //                 });

    //             } else {
    //                 this.vehicleData = [];
    //                 this.originalVehicleData = [];
    //                 this.noRecordFound = true;
    //             }
    //         })
    //         .catch(error => {
    //             console.error('Error fetching vehicle details:', error.body ? error.body.message : error.message);
    //             this.vehicleData = [];
    //             this.originalVehicleData = [];
    //             this.noRecordFound = true;
    //         });
    // }
    fetchVehicleDetails() {
        getVehicleDetails({ mainContractorId: this.mainContractorId })
            .then(result => {
                console.log('result-->', result);

                if (result && result.length > 0) {
                    this.vehicleData = result.map(item => {
                        const v = item.vehicle || {};

                        return {
                            ...v,
                            history: item.history || [],
                            frmtOnboardDate: this.formatDate(v.Onboarded_Date__c, false),
                            frmtOffboardDate: this.formatDate(v.Offboarded_Date__c, false),
                            visibleRecordMenu: false,
                            enableOnBoardMenu: v.Fleet_Status__c === 'Unavailable',
                            enableOffBoardMenu: v.Fleet_Status__c !== 'Unavailable'
                        };
                    });

                    this.originalVehicleData = [...this.vehicleData];
                    this.noRecordFound = false;
                } else {
                    this.vehicleData = [];
                    this.originalVehicleData = [];
                    this.noRecordFound = true;
                }
            })
            .catch(error => {
                console.error('Error fetching vehicle details:', error.body ? error.body.message : error.message);
                this.vehicleData = [];
                this.originalVehicleData = [];
                this.noRecordFound = true;
            });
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