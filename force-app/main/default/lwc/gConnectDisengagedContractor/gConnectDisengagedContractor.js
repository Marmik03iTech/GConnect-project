import { LightningElement, api, track,wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getUserContact from '@salesforce/apex/AccountMainContractorController.getUserContact';
import getMCandSCDetails from '@salesforce/apex/AccountMainContractorController.getMCandSCDetails';
import { CurrentPageReference } from 'lightning/navigation';

import getMCDepotDetails from '@salesforce/apex/AccountMainContractorController.getMCDepotDetails';
import getEndUserMCDepotDetails from '@salesforce/apex/AccountMainContractorController.getEndUserMCDepotDetails';
import getRolePicklistValues from '@salesforce/apex/AccountMainContractorController.getRolePicklistValues';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';
import USER_ID from "@salesforce/user/Id";



export default class GConnectDisengagedContractor extends NavigationMixin(LightningElement) {

    @api recordId;
    @track data = [];
    @track originalData = [];
    @track fileUploadIcon = `${HEADER_ICONS}/HeaderIcons/FileUpload.png`;
    @track ascDscIcon = `${HEADER_ICONS}/HeaderIcons/AscDsc.png`;
    @track recordMenuIcon = `${HEADER_ICONS}/HeaderIcons/RecordMenu.png`;

    @track collectDetails = {};
    @track depotList = [];
    @track depotOptions = [];
    @track relatedDepotOptions = [];
    @track selectedDepotName;
    @track roleOptions = [];
    @track error;
    @track contactId;
    selectedTabLabel;
    isDisengagedActive = true;
    isFailedInductionActive = false;
    @track siteNameOption = [];
    @track isEvidenceComplete = false;
    @track selectedContractor = {};
    @track parsedResultForDepot = [];
    SelectEndUser;
    selectDepot;
    selectedRole;
    @track currentIndex;

    @track scStatusList = ['Disengaged' , 'Failed Onboarding'];
    @track globalSearchValue = null;

    @track currentPageDisengaged = 1;
    @track currentPageFailed = 1;
    @track recordsPerPage = 25;

    @track noRecordFound = false;



    tabs = [
        { id: 1, label: "Disengaged", isActive: true },
        { id: 2, label: "Failed Onboarding", isActive: false },
    ]

    get totalPagesDisengaged() {
        return Math.ceil(this.data.length / this.recordsPerPage);
    }

    get paginatedDataDisengaged() {
        const startIndex = (this.currentPageDisengaged - 1) * this.recordsPerPage;
        const endIndex = startIndex + this.recordsPerPage;
        return this.data.slice(startIndex, endIndex); 
    }

    get disableNextDisengagedButton() {
        return this.currentPageDisengaged === this.totalPagesDisengaged;
    }

    get disablePreviousDisengagedButton() {
        return this.currentPageDisengaged === 1;
    }

    handleNextDisengagedPage() {
        if (this.currentPageDisengaged < this.totalPagesDisengaged) {
            this.currentPageDisengaged = this.currentPageDisengaged + 1 ;
        }
    }

    handlePreviousDisengagedPage() {
        if (this.currentPageDisengaged > 1) {
            this.currentPageDisengaged = this.currentPageDisengaged - 1;
        }
    }

    handleOnchangeInputDisengagedPage(event){
        const inputPage = Number(event.target.value);
        // console.log('input Page : '+inputPage);
        

        // Check if the "Enter" key was pressed
        if (event.key === 'Enter') {
            if (inputPage >= 1 && inputPage <= this.totalPagesDisengaged) {
                this.currentPageDisengaged = inputPage; // Navigate to the entered page
            } else {
                // Optionally, reset the input or show an error if the page number is invalid
                event.target.value = this.currentPageDisengaged;
            }
        }
    }

    //------------------------------------------------------------------

    get totalPagesFailed() {
        return Math.ceil(this.data.length / this.recordsPerPage);
    }

    get paginatedDataFailed() {
        const startIndex = (this.currentPageFailed - 1) * this.recordsPerPage;
        const endIndex = startIndex + this.recordsPerPage;
        return this.data.slice(startIndex, endIndex); 
    }

    get disableNextFailedButton() {
        return this.currentPageFailed === this.totalPagesFailed;
    }

    get disablePreviousFailedButton() {
        return this.currentPageFailed === 1;
    }

    handleNextFailedPage() {
        if (this.currentPageFailed < this.totalPagesFailed) {
            this.currentPageFailed = this.currentPageFailed + 1 ;
        }
    }

    handlePreviousFailedPage() {
        if (this.currentPageFailed > 1) {
            this.currentPageFailed = this.currentPageFailed - 1;
        }
    }

    handleOnchangeInputFailedPage(event){
        const inputPage = Number(event.target.value);
        // console.log('input Page : '+inputPage);
        

        // Check if the "Enter" key was pressed
        if (event.key === 'Enter') {
            if (inputPage >= 1 && inputPage <= this.totalPagesFailed) {
                this.currentPageFailed = inputPage; // Navigate to the entered page
            } else {
                // Optionally, reset the input or show an error if the page number is invalid
                event.target.value = this.currentPageFailed;
            }
        }
    }

    @wire(CurrentPageReference)
    getPageParameters(currentPageReference) {
        if (currentPageReference) {
            if(this.originalData != null){
                this.data = [...this.originalData];
            }
            this.globalSearchValue = currentPageReference.state.name;
            
            if(this.globalSearchValue != null && this.data != null){
                this.data = this.data.filter(contractor => {
                    const nameMatch = !this.globalSearchValue.toLowerCase() || contractor.Client_Name__c.toLowerCase().includes(this.globalSearchValue.toLowerCase());
                    return nameMatch;
                });
            }
        }
    }

    handleTabClick(event) {
        this.selectedTabLabel = event.target.dataset.tab;
        this.tabs.forEach(tab => {
            this.isActive = tab.label === this.selectedTabLabel;
        });

        const tabItems = this.template.querySelectorAll('.tab');
        tabItems.forEach(item => item.classList.remove('selectedTab'));
        event.currentTarget.classList.add('selectedTab');

        if (this.selectedTabLabel === 'Disengaged') {
            this.isDisengagedActive = true;
            this.isFailedInductionActive = false;
            this.data = [...this.originalData];
            this.data = this.data.filter(contractor => {
                return (contractor.SC_Status__c.toLowerCase().includes('disengaged'));
            });
            this.noRecordFound = this.data.length == 0 ? true: false;
        }
        else if (this.selectedTabLabel === 'Failed Onboarding') {
            this.isFailedInductionActive = true;
            this.isDisengagedActive = false;
            this.data = [...this.originalData];
            this.data = this.data.filter(contractor => {
                return (contractor.SC_Status__c.toLowerCase().includes('failed onboarding'));
            });

            this.noRecordFound = this.data.length == 0 ? true: false;
            
        }

    }

    adjustIndicator(tabElement) {
        const indicator = this.template.querySelector('.tab-indicator');
        indicator.style.width = tabElement.offsetWidth + 'px';
        indicator.style.transform = `translateX(${tabElement.offsetLeft}px)`;
    }

    handleAscDscClick(event) {
        const fieldName = event.currentTarget.dataset.field;
        let sortedData = [...this.data];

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

        this.data = sortedData;
    }

    

    // Function to calculate the difference between two dates
    calculateDateDifference(engagedDate, disengagedDate) {
        if (!engagedDate || !disengagedDate) {
            return 'N/A';
        }
        let startDate = new Date(engagedDate);
        let endDate = new Date(disengagedDate);

        let years = endDate.getFullYear() - startDate.getFullYear();
        let months = endDate.getMonth() - startDate.getMonth();
        let days = endDate.getDate() - startDate.getDate();

        if (days < 0) {
            months--;
            days += new Date(endDate.getFullYear(), endDate.getMonth(), 0).getDate();
        }

        if (months < 0) {
            years--;
            months += 12;
        }

        let length = '';
        if (years > 0) length += `${years} year${years > 1 ? 's' : ''} `;
        if (months > 0) length += `${months} month${months > 1 ? 's' : ''} `;
        if (days > 0) length += `${days} day${days > 1 ? 's' : ''}`;

        return length.trim() || '0 days';
    }

    onchangeSCDetails(event) {
        const value = event.target.value.toLowerCase();

        // Update the relevant property based on the name of the input field
        if (event.target.name === 'SearchName') {
            this.searchName = value;
        } else if (event.target.name === 'SelectEndUser') {
            this.selectEndUser = value;
            this.selectedValueEndUser = event.target.value;
        } else if (event.target.name === 'selectDepot') {
            this.selectDepot = value;
            this.selectedValueDepot = event.target.value;
        } else if (event.target.name === 'role') {
            this.selectedRole = value;
            this.selectedValueRole = event.target.value;
            
        }

        // Filter the data based on all selected criteria
        this.data = this.originalData.filter(contractor => {
            const nameMatch = !this.searchName || contractor.Client_Name__c.toLowerCase().includes(this.searchName);
            const endUserMatch = !this.selectEndUser || contractor.End_User_Name__c.toLowerCase().includes(this.selectEndUser);
            const depotMatch = !this.selectDepot || contractor.Depot_Name__c.toLowerCase().includes(this.selectDepot);
            const roleMatch = !this.selectedRole || contractor.Role__c.toLowerCase().includes(this.selectedRole);
            

            return nameMatch && endUserMatch && depotMatch && roleMatch;
        });
    }


    connectedCallback() {
        this.isLoading = true;
        this.selectedTabLabel = 'Disengaged';

  

        const style = document.createElement('style');
        style.innerText = `
                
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
                } 
                .file-upload-modal .slds-modal__container{
                    max-width: 28rem !important; 
                } 
        `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 100);


        getUserContact({ userId: USER_ID })
            .then(result => {
                this.contactId = result;

                getMCandSCDetails({ contactId: this.contactId, scStatusList: this.scStatusList })
                    .then(result => {
                        
                        if (result == null) {
                            this.noRecordFound = true;
                            this.isLoading = false;
                            return;
                        }

                        // this.data = JSON.parse(result);
                        this.originalData = JSON.parse(JSON.stringify(result));
                        this.data = [...this.originalData];

                        console.log(" MC SC Disengaged data"+this.data);
                        console.log(" MC SC Disengaged data@@@"+JSON.stringify(this.data));
                        
                        this.data.forEach(contractor => {
                            contractor.lengthOfEngagement = this.calculateDateDifference(contractor.Engaged_Date__c, contractor.Disengaged_Date__c);
                        });



                        for (let x in this.data) {
                            this.data[x].visibleRecordMenu = false;
                            this.data[x].hasProfilePic = this.data[x].hasOwnProperty('ProfilePic_Base64') && this.data[x].ProfilePic_Base64 !== null ? true : false;
                            this.data[x].hasBackCheckFail = this.data[x].hasOwnProperty('Background_Check_Status__c') && this.data[x].Background_Check_Status__c == 'Fail' ? true : false;
                            this.data[x].hasToxicCheckFail = this.data[x].hasOwnProperty('Toxicology_Status__c') && this.data[x].Toxicology_Status__c == 'Fail' ? true : false;
                            if (this.data[x].hasBackCheckFail && this.data[x].hasToxicCheckFail) {
                                this.data[x].disengagedReason = 'Toxicology and Background Check Failed';
                            } else if (this.data[x].hasBackCheckFail) {
                                this.data[x].disengagedReason = 'Background Check Failed';
                            } else if (this.data[x].hasToxicCheckFail) {
                                this.data[x].disengagedReason = 'Toxicology Check Failed';
                            }

                            if(!(this.data[x].hasOwnProperty('Role__c'))){
                                this.data[x].Role__c = '';
                            }

                            if(!(this.data[x].hasOwnProperty('End_User_Name__c'))){
                                this.data[x].End_User_Name__c = '';
                            }

                            if(!(this.data[x].hasOwnProperty('Depot_Name__c'))){
                                this.data[x].Depot_Name__c = '';
                            }
                        }

                        console.log('this.data--> Dis Engaged',  JSON.parse(JSON.stringify(this.data)));

                        if(this.globalSearchValue != null){
                            this.data = this.data.filter(contractor => {
                                const nameMatch = !this.globalSearchValue.toLowerCase() || contractor.Client_Name__c.toLowerCase().includes(this.globalSearchValue.toLowerCase());
                                return nameMatch;
                            });
                        }

                        this.data = this.data.filter(contractor => {
                            return (contractor.SC_Status__c.toLowerCase().includes('disengaged'));
                        });
                        this.isLoading = false;
                    })
                    .catch(error => {
                        console.log('error12 @@', error);
                    });

                setTimeout(() => {

                    getEndUserMCDepotDetails({ contactId: this.contactId })
                        .then((result) => {
                            this.parsedResultForDepot = JSON.parse(result);

                            const uniqueDepotNames = new Set();
                            var uniqueEndUser = {};
                            this.parsedResultForDepot.forEach(item => {
                                if (item.End_User_Account__c) {
                                    if (uniqueEndUser[item.End_User_Account__c] == undefined) {
                                        uniqueDepotNames.add(item);
                                        uniqueEndUser[item.End_User_Account__c] = item;
                                    }


                                }
                            });
                            // Convert set to array and format options
                            this.depotOptions = [{ label: 'None', value: '' },
                            ...Array.from(uniqueDepotNames).map(item =>
                            ({
                                label: item.End_User_Account__r.Name,
                                value: item.End_User_Account__r.Name
                            }))
                            ];

                            this.relatedDepotOptions = [{ label: 'None', value: '' },
                            ...Array.from(this.parsedResultForDepot).map(item =>
                            ({
                                label: item.Name,
                                value: item.Name
                            }))
                            ];

                        })
                        .catch((error) => {
                            console.log('Error:', error);
                            this.spinner = false;
                        });


                    getMCDepotDetails({ contactId: this.contactId })
                        .then((response) => {
                            if (response != null) {
                                var depotResult = JSON.parse(response);
                                for (var i = 0; i < depotResult.length; i++) {
                                    this.collectdepots = {
                                        'label': depotResult[i].label,
                                        'value': depotResult[i].value
                                    };
                                    this.depotList = [...this.depotList, this.collectdepots];
                                    this.spinner = false;
                                }
                            }

                        })
                        .catch((error) => {
                            console.log('Error:', error);
                            this.spinner = false;
                        });

                }, 3000);

                getRolePicklistValues({ contactId: this.contactId })
                .then(data => {
    
                    this.roleOptions = [{ label: 'None', value: '' }];
                    this.roleOptions = this.roleOptions.concat(data.map(role => {
                        return { label: role, value: role };
                    }));
                })
                .catch(error => {
                    console.error('Error fetching role picklist values:', error);
                });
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

    handleAddContractor(event) {
        this.visibleNewContractorModal = true;
    }

    handleFinished(event) {
        this.visibleNewContractorModal = false;
    }
    closeModal() {
        this.selectedContractor = {};
        this.visibleNewContractorModal = false;
        this.visibleUploadSection = false;
        this.backGroundCheckVar = '';
    }

    handleDriverProfile(event) {

        let selectedDriverId = event.target.dataset.selectedId;
        let selectedDriverData = this.data.filter(record => record.Id === selectedDriverId);

        // this[NavigationMixin.Navigate]({
        //     type: 'comm__namedPage',
        //     attributes: {
        //         name: 'Driver_Profile__c'
        //     },
        //     state: {
        //         recordId: selectedDriverId
        //     }
        // });
        let baseUrl = window.location.origin;

        let targetUrl = `${baseUrl}/mcsite/s/driver-profile?recordId=${selectedDriverId}`;

        // Open in a new browser tab
        window.open(targetUrl, '_blank');
    }

    handleRecordMenuClick(event) {
        let selectedDriverId = event.target.dataset.selectedId;
        event.stopPropagation();

        this.data = this.data.map(contractor => {
            if (contractor.Id === selectedDriverId) {
                return { ...contractor, visibleRecordMenu: !contractor.visibleRecordMenu };
            } else {
                return { ...contractor, visibleRecordMenu: false }; // Hide menu for other records
            }
        });
    }

    handleOutsideClick(event) {

        this.data = this.data.map(contractor => {
            const dropdownMenu = this.template.querySelector('.dropdownMenu');

            if (contractor.visibleRecordMenu && (!dropdownMenu || !dropdownMenu.contains(event.target))) {
                return { ...contractor, visibleRecordMenu: false };
            }
            return contractor;
        });
    }


    disconnectedCallback() {
        document.removeEventListener('click', this.handleOutsideClick.bind(this));
    }

}