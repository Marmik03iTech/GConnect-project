import { LightningElement, api, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import ORG_URL from '@salesforce/label/c.MC_Site_URL';
import getMultiplePicklistValues from '@salesforce/apex/ConnectAppController.getMultiplePicklistValues';
import getContractorDetails from '@salesforce/apex/AccountMainContractorController.getContractorDetails';
import getRTWandDLfiles from '@salesforce/apex/AccountMainContractorController.getRTWandDLfiles';
import updateAccountClient from '@salesforce/apex/AccountMainContractorController.updateAccountClient';
import getIncidentLogList from '@salesforce/apex/IncidentController.getIncidentLogList';
import updateIncidents from '@salesforce/apex/IncidentController.updateIncidents';
import getMCDepotDetails from '@salesforce/apex/MainContractorController.getMCDepotDetails';
import getEndUserMCDepotDetails from '@salesforce/apex/MainContractorController.getEndUserMCDepotDetails';
import getUserContact from '@salesforce/apex/AccountMainContractorController.getUserContact';
import createNewDepotAssociation from '@salesforce/apex/AccountMainContractorController.createNewDepotAssociation';
import createRTWandDLDocument from '@salesforce/apex/AccountMainContractorController.createRTWandDLDocument';
import USER_ID from "@salesforce/user/Id";


export default class GConnectDriverProfile extends LightningElement {

@api recordId;
@track recordData;

@track fileDownloadIcon = `${HEADER_ICONS}/HeaderIcons/Download.png`;
@track recordMenuIcon = `${HEADER_ICONS}/HeaderIcons/RecordMenu.png`;
@track crossIcon = `${HEADER_ICONS}/HeaderIcons/CrossIcon.png`;
@track viewIcon = `${HEADER_ICONS}/HeaderIcons/viewIcon.png`;
@track editIcon = `${HEADER_ICONS}/HeaderIcons/editIcon.png`;
@track deleteIcon = `${HEADER_ICONS}/HeaderIcons/deleteIcon.png`;
@track orgUrl = ORG_URL;

@track tabMenu = [];
@track tabDocMenu = [];
@track openNewIncident = false;
@track dataLoad = false;
@track isSpinner = false;

@track hasFrontDLImage = false;
@track dlFrontImage;

@track hasBackDLImage = false;
@track dlBackImage;

@track hasFrontRTWImage = false;
@track rtwFrontImage;

@track hasBackRTWImage = false;
@track rtwBackImage;

@track isContractorSelect = true;
@track isFinacialSelect = false;
//@track isVehicleSelect = false;
@track isIncidentsSelect = false;
@track isInvoicesSelect = false;

@track isDocumentSelect = true;
@track isContractSelect = false;

@track defaultMenuId;
@track defaultDocMenuId;

@track updateJsonData = {};

@track incidentLogList;
@track incidentLogsAvailiable = true;

@track showViewIncidentModal = false;
@track showEditIncidentModal = false;
@track selectedIncidentId;
@track incidentViewIndex;
@track incidentViewRecord = {};
@track editIncidentRecord;
@track type_option = [];
@track status_option = [];
@track SearchName;
@track orginalIncidentData = [];
@track openNewDepotModal = false;
@track collectDetails = {};
@track parsedResultForDepot = [];
@track depotList = [];
@track selectedDepot;
@track SelectedEndUser;
@track relatedDepotOptions = [];
@track showNoteError = false;

@track showError = false;
errorMessage = '';

@track showSuccessMessage = false;
@track showErrorMessage = false;
@track showDepotData = false;
@track depotMessage = '';
@track contactId;

defaultActiveTabId;
@wire(CurrentPageReference)
getPageReference(pageRef) {
    if (pageRef) {
        this.recordId = pageRef.state.recordId;
        this.getDriverProfileData();
    }
}

constructor() {
    super();
    this.tabMenu = [
        {
            id: '1',
            label: 'Contractor Information',
            selected: true,
        },
        {
            id: '2',
            label: 'Financial Information',
            selected: false,
        },
        /*{
            id: '3',
            label: 'Incident Log',
            selected: false,
        },
     
        {
            id: '4',
            label: 'Invoices',
            selected: false,
        }*/
    ];

    this.tabDocMenu = [
        {
            id: '1',
            label: 'Documents',
            selected: true,
        },
        {
            id: '2',
            label: 'Contracts',
            selected: false,
        }
    ];
}

@wire(getMultiplePicklistValues, { objectName: 'Incident__c', fieldNames: ['Type__c', 'Status__c'] })
wiredPicklistOptions({ error, data }) {
    if (data) {
        if (data.Type__c) {
            this.type_option = data.Type__c.map(value => {
                return { label: value, value: value };
            });
        }

        if (data.Status__c) {
            this.status_option = data.Status__c.map(value => {
                return { label: value, value: value };
            });
        }

    } else if (error) {
        console.error('Error in getting Picklist Values:', error);
    }
}

getDriverProfileData() {
    
    getContractorDetails({ recordId: this.recordId })
        .then(result => {
            if (result != null) {

                this.recordData = JSON.parse(JSON.stringify(result[0]));

                this.isSpinner = false;
                this.recordData.isStatusEngaged = this.recordData.hasOwnProperty('App_SC_Status__c') && this.recordData.App_SC_Status__c == 'Engaged' ? true : false;
                this.recordData.isStatusDisengaged = this.recordData.hasOwnProperty('App_SC_Status__c') && this.recordData.App_SC_Status__c == 'Disengaged' ? false : true;

                this.recordData.hasProfilePic = this.recordData.hasOwnProperty('ProfilePic_Base64') && this.recordData.ProfilePic_Base64 !== null ? true : false;
                this.recordData.hasdepotIcon = this.recordData.hasOwnProperty('Depot_logo__c') && this.recordData.Depot_logo__c !== null ? true : false;

                this.recordData.hasAccessCode = this.recordData.hasOwnProperty('Access_Code__c') && this.recordData.Access_Code__c !== null ? true : false;
                this.recordData.hasSettledStatus = this.recordData.hasOwnProperty('Settled_Status__c') && this.recordData.Settled_Status__c !== null ? true : false;
                this.recordData.hasBiometric = this.recordData.hasOwnProperty('Biometric_Evidence__c') && this.recordData.Biometric_Evidence__c !== null ? true : false;
                this.recordData.hasEntryDate = this.recordData.hasOwnProperty('Date_of_Entry__c') && this.recordData.Date_of_Entry__c !== null ? true : false;
                this.recordData.hasRTWDoc = this.recordData.hasOwnProperty('Right_to_work_document__c') && this.recordData.Right_to_work_document__c !== null ? true : false;
                this.recordData.hasExpiryDate = this.recordData.hasOwnProperty('RTW_Expiry_Date__c') && this.recordData.RTW_Expiry_Date__c !== null ? true : false;


                if (this.recordData.hasOwnProperty('Engaged_Date__c') && this.recordData.Engaged_Date__c !== null) {
                    this.recordData.Engaged_Date = this.formatDateToDDMMYYYY(this.recordData.Engaged_Date__c);
                } else {
                    this.recordData.Engaged_Date = '-';
                }
                if (this.recordData.hasOwnProperty('Disengaged_Date__c') && this.recordData.Disengaged_Date__c !== null) {
                    this.recordData.Disengaged_Date = this.formatDateToDDMMYYYY(this.recordData.Disengaged_Date__c);
                } else {
                    this.recordData.Disengaged_Date = '-';
                }
                if (this.recordData.hasOwnProperty('Date_of_Birth__c') && this.recordData.Date_of_Birth__c !== null) {
                    this.recordData.Date_of_Birth = this.formatDateToDDMMYYYY(this.recordData.Date_of_Birth__c);
                } else {
                    this.recordData.Date_of_Birth = '-';
                }

                if (this.recordData.hasOwnProperty('Previous_Address_Line_1__c') && this.recordData.Previous_Address_Line_1__c !== null) {
                    this.recordData.showPreviousAddress = true;
                } else {
                    this.recordData.showPreviousAddress = false;
                }

                this.recordData.National_Insurance_Number__c = this.recordData.hasOwnProperty('National_Insurance_Number__c') && this.recordData.National_Insurance_Number__c !== null ? this.recordData.National_Insurance_Number__c : 'N/A';
                this.recordData.URT_Number_Entry__c = this.recordData.hasOwnProperty('URT_Number_Entry__c') && this.recordData.URT_Number_Entry__c !== null ? this.recordData.URT_Number_Entry__c : 'N/A';
                this.recordData.VAT_Number_Entry__c = this.recordData.hasOwnProperty('VAT_Registration_Number__c') && this.recordData.VAT_Registration_Number__c !== null ? this.recordData.VAT_Registration_Number__c : 'N/A';
								this.recordData.VAT_Number_Entry__c = this.recordData.hasOwnProperty('aed0n7__VAT_Registration_Number__c') && this.recordData.aed0n7__VAT_Registration_Number__c !== null && this.recordData.aed0n7__VAT_Registration_Number__c !== '' ? this.recordData.aed0n7__VAT_Registration_Number__c : this.recordData.VAT_Number_Entry__c;

            }
            else {
                console.error('No Driver Details Found!');
            }

        }).catch(error => {
            console.error('Error in Fetching Driver Details', error);
            // Try to extract a meaningful error message
if (error && error.body && error.body.message) {
    errorMessage = error.body.message;
} else if (error && error.message) {
    errorMessage = error.message;
}

// Show toast
this.dispatchEvent(
    new ShowToastEvent({
        title: 'Error',
        message: errorMessage,
        variant: 'error',
        mode: 'sticky'
    })
);
        });

    getRTWandDLfiles({ accountId: this.recordId, fileType: 'DL' })
        .then(result => {
            if (result != null) {
                if (result.Front != null) {
                    this.hasFrontDLImage = true;
                    this.dlFrontImage = result.Front;
                }
                if (result.Back != null) {
                    this.hasBackDLImage = true;
                    this.dlBackImage = result.Back;
                }
            }
        })
        .catch(error => {
            console.error('Error in fetching DL images', error.body.message);
        });

    getRTWandDLfiles({ accountId: this.recordId, fileType: 'RTW' })
        .then(result => {
            if (result != null) {
                if (result.Front != null) {
                    this.hasFrontRTWImage = true;
                    this.rtwFrontImage = result.Front;
                }
                if (result.Back != null) {
                    this.hasBackRTWImage = true;
                    this.rtwBackImage = result.Back;
                }
            }
        })
        .catch(error => {
            console.error('Error in fetching RTW images', error.body.message);
        });
}

onchangeincidentDetails(event) {
    const value = event.target.value.toLowerCase();
    
    // Update the relevant property based on the name of the input field
    if (event.target.name === 'SearchName') {
        this.searchName = value;
    }
    
    
    this.incidentLogList = this.orginalIncidentData.filter(contractor => {
        const nameMatch = !this.searchName || contractor.Name.toLowerCase().includes(this.searchName);
        return nameMatch;
    });

}

connectedCallback() {
    this.isSpinner = true;
    const selectedMenuTab = this.tabMenu.find(tab => tab.selected === true);
    this.defaultMenuId = selectedMenuTab ? selectedMenuTab.id : null;

    const selectedDocTab = this.tabDocMenu.find(tab => tab.selected === true);
    this.defaultDocMenuId = selectedDocTab ? selectedDocTab.id : null;
    this.defaultActiveTabId = this.template.querySelector('.Information')?.dataset.menuid;

    setTimeout(() => {
        const targetDiv = this.template.querySelector('.target-div');
        targetDiv.style.height = '100vh';
        targetDiv.style.height = 'unset';
    }, 100);

    document.addEventListener('click', this.handleOutsideClick.bind(this));

    getUserContact({ userId: USER_ID })
        .then(result => {
            this.contactId = result;
            getEndUserMCDepotDetails({ contactId: result })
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
                this.depotOptions = Array.from(uniqueDepotNames).map(item => ({ label: item.End_User_Account__r.Name, value: item.End_User_Account__c }));


            })
            .catch((error) => {
                console.log('Error:', error);
                this.spinner = false;
            });

            getMCDepotDetails({ contactId: result })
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

        });

    const style = document.createElement('style');
    style.innerText = `
                
                .inputbold lightning-input label {
                    font-weight: bold !important;
                    color: black !important;
                }  
                .search_btn input {
                        padding: 12px 45px !important;
                        line-height: 20px !important;
                        border-radius: 10px !important;
                    }   
                        .admin_note label{
                            display:none;
                        }

        `;
    setTimeout(() => {
        this.template.querySelector('.overrideStyle').appendChild(style);
    }, 100);


}

handleTabItemClick(event) {
    let currentTab = event.currentTarget.dataset.menuid;
    this.tabMenu.forEach(item => {
        if (item.id === currentTab) {
            item.selected = true;
        } else {
            item.selected = false;
        }
    });

    let selectedTab = event.currentTarget.dataset.tabName;
    this.deactivateAllMenuTab();
    if (selectedTab == 'Contractor Information') {
        this.isContractorSelect = true;
    } else if (selectedTab == 'Financial Information') {
        this.isFinacialSelect = true;
    }
    
    else if (selectedTab == 'Incident Log') {
        this.isIncidentsSelect = true;
        this.getIncidentLogs();
    }
    else if (selectedTab == 'Invoices') {
        this.isInvoicesSelect = true;
    }
}

deactivateAllMenuTab() {
    this.isContractorSelect = false;
    this.isFinacialSelect = false;
    //this.isVehicleSelect = false;
    this.isIncidentsSelect = false;
    this.isInvoicesSelect = false
}

handleDocTabItemClick(event) {

    let currentTab = event.currentTarget.dataset.docmenuid;
    this.tabDocMenu.forEach(item => {
        if (item.id === currentTab) {
            item.selected = true;
        } else {
            item.selected = false;
        }
    });
    let selectedTab = event.currentTarget.dataset.tabName;
    this.deactivateAllDocMenuTab();
    if (selectedTab == 'Documents') {
        this.isDocumentSelect = true;
    } else if (selectedTab == 'Contracts') {
        this.isContractSelect = true;
    }
}

deactivateAllDocMenuTab() {
    this.isDocumentSelect = false;
    this.isContractSelect = false;
}

handleNewIncident(event) {
    this.openNewIncident = true;
}

closehandleNewIncident(event) {
    this.openNewIncident = false;
}

handleCloseSuccessModal(event) {
    this.openNewIncident = false;
}

handleSaveContractor(event) {
    let allFieldsValid = true;
    let inputFields = this.template.querySelectorAll('.admin_note');
    
    inputFields.forEach(inputField => {
        inputField.reportValidity();
        if (!inputField.checkValidity()) {
            allFieldsValid = false;
            inputField.focus();
        }
    });

    if (allFieldsValid) {
        this.updateContractorDetails();
    }
    
}

handleContractorChange(event) {
    this.updateJsonData.Id = this.recordId;
    if (event.target.name == "adminNotes") {
        if (event.target.value == null) {
            return;
        }
        let adminNotes = event.target.value;
        this.updateJsonData.Admin_Notes__c = adminNotes;
    }

}

updateContractorDetails() {
    if (Object.keys(this.updateJsonData).length === 0) {
        return;
    }
 
    
    updateAccountClient({ selectedContractorToUpdate: this.updateJsonData })
        .then(() => {
            const toastEvt = new ShowToastEvent({ title: 'Success', message: 'Data successfully updated!', variant: 'success' });
            this.dispatchEvent(toastEvt);
        })
        .catch(error => {
            console.error('Error updating contractor details: ', error);
        });
}

handleDownloadDoc(event) {

    let docType = event.target.dataset.docType;
    let docId = null;
    if (docType == 'BgCheck') {
        docId = this.recordData.BackgroundCheck_Doc;
    }
    else if (docType == 'TxCheck') {
        docId = this.recordData.Toxicology_Doc;
    }
    let url = '/sfc/servlet.shepherd/document/download/' + docId + '?operationContext=S1'
    window.open(this.orgUrl + url);
}

handleDisengage(event) {
    this.updateJsonData.Id = this.recordId;
    this.updateJsonData.SC_Status__c = 'Disengaged';
    this.updateContractorDetails();
    window.location.reload();
}
handleNewDepot(event) {
    this.openNewDepotModal = true;
    this.showDepotData = true;
    this.showSuccessMessage = false;
}
closeDepotModal(){
    this.openNewDepotModal = false;
}


onchangeDepotDetails(event) {
    
    if (event.target.name === 'SelectedEndUser') {
        const selectedEndUser = event.detail.value;


        if (selectedEndUser) {

            const filteredDepots = this.parsedResultForDepot.filter(item =>
                item.End_User_Account__c && item.End_User_Account__c === selectedEndUser
            );

            this.relatedDepotOptions = filteredDepots.map(item => ({ label: item.Name, value: item.Id }));
          
            
        } else {
            this.relatedDepotOptions = [];
        }
    }
    this.collectDetails[event.target.name] = event.target.value;

}

submitAssignedDepot() { 
    let allFieldsValid = true;
    const inputFields = this.template.querySelectorAll('.SelectEndUserValid,.depotValid');

    inputFields.forEach(inputField => {
        let value = inputField.value;

        if (!inputField.classList.contains('depotValid') && !inputField.classList.contains('SelectEndUserValid')) {
            value = value.trim();
        }
        inputField.value = value;
        inputField.reportValidity();
        if (!inputField.checkValidity()) {
            allFieldsValid = false;
            inputField.focus();
        }
    });

    if (allFieldsValid) {
        this.spinner = true;
        
        this.collectDetails['mainContractorID'] = this.recordData.Main_Contractor__c;
        this.collectDetails['applicationID'] = this.recordId;
        this.collectDetails['accountID'] = this.recordData.Account__c;
     
   
        createNewDepotAssociation({ SCDetails: JSON.stringify(this.collectDetails) })
            .then((response) => {
              
                
                if (response.includes('already')) {
                    this.showSuccessMessage = false;
                   
                    this.showToast('Error', response, 'error');
                    
                } else if (response === 'Success') {
                    this.getDriverProfileData();
                    this.showSuccessMessage = true;
                    this.showErrorMessage = false;
                    this.showDepotData = false;
                    this.depotMessage = 'Depot Assigned Successfully!!!';
                }
                this.spinner = false;
            })
            .catch((error) => {
                this.depotMessage = error.body ? error.body.message : 'Failed to associate account';
                this.spinner = false;
                this.showToast('Error', this.depotMessage, 'error');
            });
    }
}



getIncidentLogs() {
    getIncidentLogList({ contractorId: this.recordId })
        .then(result => {
            if (result != null) {
                this.orginalIncidentData = result;
                this.incidentLogList = [...this.orginalIncidentData];
                this.incidentLogsAvailiable = true;
                this.incidentLogList.forEach((item) => {
                    item.visibleRecordMenu = false;
                    item.DateofIncident = new Date(item.Date_of_Incident__c).toLocaleString('en-GB', {
                        timeZone: 'Europe/London',
                        year: 'numeric', month: '2-digit', day: '2-digit',
                        hour: '2-digit', minute: '2-digit',
                        hour12: false
                    });
                });
            }
            else {
                this.incidentLogsAvailiable = false;
            }

        }).catch(error => {
            console.error('Error in Fetching Driver Details', error);
        });
}

handleIncidentViewEditClick(event) {
    const actionType = event.currentTarget.dataset.actionType;
    const recordId = event.currentTarget.dataset.selectedId;
    this.selectedIncidentId = recordId;
    if (actionType === 'view') {
        this.showViewIncidentModal = true;
        this.showEditIncidentModal = false;
    }

    if (actionType === 'edit') {
        this.showViewIncidentModal = false;
        this.showEditIncidentModal = true;
    }
    
}

handleIncidentDeleteClick(event) {
    const recordId = event.currentTarget.dataset.selectedId;

    if (this.incidentViewIndex >= 0 && this.incidentViewIndex < this.incidentLogList.length) {
        // Use splice to remove the object at incidentViewIndex  
        this.incidentLogList[this.incidentViewIndex].Void__c = true;
        updateIncidents({ incidentIds: [recordId], incidentUpdateData: this.incidentLogList[this.incidentViewIndex] })
            .then(result => {
                if (result === 'SUCCESS') {

                    this.incidentLogList.splice(this.incidentViewIndex, 1);

                    for (let x in this.orginalIncidentData) {
                        if (recordId === this.orginalIncidentData[x].Id) {
                            this.orginalIncidentData.splice(x, 1);
                        }
                    }
                    this.showToast('Success', 'Incident deleted successfully', 'success');
                }
            })
            .catch(error => {
                console.log('Error updating incident: ', error);
            });
    }



}


handleNewIncidentRecord(event){
    this.getIncidentLogs();
    
}

showToast(title, message, variant) {
    const event = new ShowToastEvent({
        title: title,
        message: message,
        variant: variant,
    });
    this.dispatchEvent(event);
}


closeIncidentModal(){
    this.showViewIncidentModal = false;
    this.showEditIncidentModal = false;
    this.getIncidentLogs();
}


handleIncidentMenuClick(event) {
    let seletedIncidentId = event.currentTarget.dataset.selectedId;
    this.incidentViewIndex = event.target.dataset.index;
    this.incidentViewRecord = this.incidentLogList[this.incidentViewIndex];
    event.stopPropagation();
    this.incidentLogList = this.incidentLogList.map(record => {
        if (record.Id === seletedIncidentId) {
            return { ...record, visibleRecordMenu: !record.visibleRecordMenu };
        } else {
            return { ...record, visibleRecordMenu: false };
        }
    });

}

handleOutsideClick(event) {
    this.incidentLogList = this.incidentLogList.map(record => {
        const dropdownMenuIncident = this.template.querySelector('.dropdownMenuIncident');
        if (record.visibleRecordMenu && (!dropdownMenuIncident || !dropdownMenuIncident.contains(event.target))) {
            return { ...record, visibleRecordMenu: false };
        }
        return record;
    });
}


formatDateToDDMMYYYY(dateValue) {
    const date = new Date(dateValue);
    const day = String(date.getDate()).padStart(2, '0');
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const year = date.getFullYear(); // Get full year
    return `${day}/${month}/${year}`; //  DD/MM/YYYY
}


disconnectedCallback() {
    document.removeEventListener('click', this.handleOutsideClick.bind(this));
}

handleDownload(event) {
const docType = event.target.dataset.doctype;
const accountId = this.recordId;
let validData = false;
if (docType == 'GConnect DL') {

    if (this.hasFrontDLImage && this.hasBackDLImage && this.recordData.Driving_Licence_Number__c) {  
        validData = true;
    }else {
        this.errorMessage = 'No Driving Licence Document available for this SubContractor';
        this.showError = true;
        console.log('this.errorMessage',this.errorMessage);
    }
}

    else if (docType == 'GConnect RTW') {

        if (this.recordData.Citizenship_Immigration_status__c && this.hasFrontRTWImage) {
            validData = true;
    
        } else if (this.recordData.Access_Code__c && this.recordData.Biometric_Evidence__c === 'No') {
            validData = true;
    
        } else {
            this.errorMessage = 'No Right to Work Document available for this SubContractor';
            this.showError = true;
        }
    
    }


if (validData) {
    createRTWandDLDocument({
        accountId: accountId,
        documentType: docType
    })
    .then(result => {
        let vfPageName;
        let fileType;
        if (docType === 'GConnect RTW') {
            vfPageName = 'RightToWorkEvidence';
            fileType = '_RTW_Evidence';
        } else if (docType === 'GConnect DL') {
            vfPageName = 'DrivingLicenceEvidence';
            fileType = '_DL_Evidence';
        } 
        const firstName = this.recordData.First_Name__c;
        const lastName = this.recordData.Last_Name__c;
        const filename = `${firstName}_${lastName}_${fileType}.pdf`;

        const vfUrl = window.location.origin + result; 
                        
        //window.open( this.orgUrl + '/apex/'+ vfPageName + '?id='+ this.recordId);
                        
                        const link = document.createElement('a');
                        link.href = this.orgUrl + '/apex/'+ vfPageName + '?id='+ this.recordId;
                        link.download = filename; // Set the desired filename
                        document.body.appendChild(link); // Required for Firefox
                        link.click();
                        document.body.removeChild(link);
    })
    .catch(error => {
        console.error("Error generating document: ", error);
    }); 

}
}
closeErrorModal() {
this.showError = false;
}


}