import {
    LightningElement,
    api,
    track,
    wire
} from 'lwc';
import createIncident from '@salesforce/apex/IncidentController.createIncident';
import getAssociateEndUserWithApp from '@salesforce/apex/IncidentController.getAssociateEndUserWithApp';
import getAssocDepotWithAppEndUser from '@salesforce/apex/IncidentController.getAssocDepotWithAppEndUser';
import getDriverandMCdata from '@salesforce/apex/IncidentController.getDriverAndMCdata';
import getMultiplePicklistValues from '@salesforce/apex/ConnectAppController.getMultiplePicklistValues';
import saveUplodededFiles from '@salesforce/apex/ImageUploaderController.saveUplodededFiles';
import uploadChunkedFile from '@salesforce/apex/ImageUploaderController.uploadChunkedFile';
import {
    ShowToastEvent
} from 'lightning/platformShowToastEvent';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';
import MC_Site_URL from '@salesforce/label/c.MC_Site_URL';


export default class GConnectIncidentModal extends LightningElement {

    @api recordId;
    @api contactId;
    @api isDeductionDisabled = false;

    @track isIncidentInputDetailsModal = true;
    @track isConfirmationModalOpen = false;
    @track isSuccessOpenModal = false;
    @track incidentDetails = {};
    @track dateOfIncident = new Date();
    @api uploadSectionName;
    @track uploadedFileCount = 0;
    @track totalFileSize = 0;
    @track errorInFileUpload = false;

    MC_Site_URL = MC_Site_URL;
    @track evidenceUploadIcon = `${HEADER_ICONS}/HeaderIcons/EvidenceUpload.png`;
    @track crossIcon = `${HEADER_ICONS}/HeaderIcons/CrossIcon.png`;
    @track successArrow = `${HEADER_ICONS}/HeaderIcons/SuccessArrow.png`;
    @track pdfIcon = `${HEADER_ICONS}/HeaderIcons/PDF.png`;
    @track uploadedFiles = [];
    @track isImage = false;
    @track errorMessage = '';
    @track incidentId;
    @track incidentname;
    @track type_option = [];
    @track endUser_option = [];
    @track depot_option = [];
    @track contentVersionId;
    @track mainContractor;
    @track driverName;
    @track allDataValid = false;


    @track isFileModuleError = false;
    @track fileModuleError = null;
    @track isFooterDisable = false;
    @track isLoading = false;
    @track isCreateDeduction = false;
    @track incidentObject = {};

    @track withDeduction = false;
    @track uploadedImages = [];


    @wire(getMultiplePicklistValues, {
        objectName: 'Incident__c',
        fieldNames: ['Type__c']
    })
    wiredPicklistOptions({
        error,
        data
    }) {
        if (data) {
            if (data.Type__c) {
                this.type_option = data.Type__c.map(value => {
                    return {
                        label: value,
                        value: value
                    };
                });
            }

        } else if (error) {
            console.error('Error in getting Incident Type Values:', error);
        }
    }

    connectedCallback() {

        if (this.recordId) {
            getAssociateEndUserWithApp({
                    recordId: this.recordId
                })
                .then(data => {
                    this.endUser_option = data.map(item => ({
                        label: item.Name,
                        value: item.End_User__c
                    }));
                })
                .catch(error => {
                    console.error('Error loading end users:', error);
                });

            getDriverandMCdata({
                    recordId: this.recordId,
                    contactId: this.contactId
                })
                .then(result => {
                    this.mainContractor = result.MCAccountName;
                    this.driverName = result.AccountName;
                })
                .catch(error => {
                    console.error('Error loading data:', error);
                });
        }
        this.incidentDetails.dateOfIncident = this.dateOfIncident;
        const style = document.createElement('style');
        style.innerText = `
                    
                    .inputbold lightning-input label {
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

            `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 100);

    }



    handleInputChange(event) {
        const fieldName = event.target.name;
        const fieldValue = event.target.value.trim();
        console.log('OUTPUT :DAte --> ',fieldValue);

        if (fieldName === 'dateOfIncident') {
            const selectedDate = fieldValue;
            //const selectedDate = new Date(fieldValue);
            const today = new Date();
            if (selectedDate > today) {
                event.target.setCustomValidity('Future dates are not allowed.');
            } else if (selectedDate === '') {
                event.target.setCustomValidity('This field cannot be empty.');
            } else {
                event.target.setCustomValidity('');
            }
            event.target.reportValidity();
            if (!event.target.checkValidity()) {
                event.target.focus();
            }
            this.incidentDetails.dateOfIncident = fieldValue + 'T00:00:00.000+0000';
            console.log(
    '👉 dateOfIncident for Apex:',
    fieldVal,
    '→',
    this.incidentDetails.dateOfIncident
);

        } else if (fieldName === 'endUser') {
            if (fieldValue != null) {
                getAssocDepotWithAppEndUser({
                        recordId: this.recordId,
                        endUserId: fieldValue
                    })
                    .then(data => {
                        this.depot_option = data.map(item => ({
                            label: item.Name,
                            value: item.Depot__c
                        }));
                    })
                    .catch(error => {
                        console.error('Error loading end users:', error);
                    });
                if (this.incidentDetails.hasOwnProperty('depot')) {
                    delete this.incidentDetails.depot;
                }
            }
        } else if (fieldName === 'depot') {
            if (this.depot_option.length <= 0) {
                event.target.setCustomValidity('No Depot associate with selected End User.');
            }
            event.target.reportValidity();
            if (!event.target.checkValidity()) {
                event.target.focus();
            }
        }
        this.incidentDetails = {
            ...this.incidentDetails,
            [fieldName]: fieldValue
        };
    }

    closeModal(event) {
        const closeEvent = new CustomEvent('callclosemethod', {
            detail: 'close'
        })
        this.dispatchEvent(closeEvent);
    }

    closeSuccessModal() {
        this.isSuccessOpenModal = false;
        const closeSuccessEvent = new CustomEvent('closesuccess', {
            detail: {
                message: 'Success modal closed'
            }
        });
        this.dispatchEvent(closeSuccessEvent);
    }

    checkValidation() {
        const allInputs = [...this.template.querySelectorAll('lightning-input, lightning-combobox')];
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
            this.isFooterDisable = true;
            const childComp = this.template.querySelector('c-g-connect-evidence-upload');

            if (childComp) {
                const fileData = childComp.getEvidenceFiles();
                if (fileData) {

                    if (fileData.evidenceFiles.length > 0) {
                        this.uploadedImages = fileData.evidenceFiles;
                        this.isFileModuleError = false;

                        // this.allDataValid = true;
                    }
                    // else { // evidence not mandatory
                    //     this.fileModuleError = 'Please! upload evidence files.';
                    //     this.isFileModuleError = true;

                    //     this.allDataValid = false;
                    //     this.isFooterDisable = false;
                    //     return;
                    // }
                } else {
                    this.isLoading = false;
                    console.error('No data returned from child component');
                }
            }

        } else {
            this.isLoading = false;
            this.isFooterDisable = false;
            if (firstInvalidField) {
                firstInvalidField.scrollIntoView({ behavior: 'smooth', block: 'center' });
                requestAnimationFrame(() => {
                    firstInvalidField.focus();
                });
            }
        }


    }


    goBackbtn() {
        this.isConfirmationModalOpen = false;
        this.isIncidentInputDetailsModal = true;

        const style = document.createElement('style');
        style.innerText = `
                
                .inputbold lightning-input label {
                    font-weight: bold !important;
                    color: black !important;
                }
        `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 10);
    }



    async uploadFileInChunks(file, parentId) {
        const CHUNK_SIZE = 750000;
        const uploadSessionId = `${file.name}_${Date.now()}`;
        let position = 0;
        const base64Data = file.base64Data;
        const totalLength = base64Data.length;
        let contentVersionId = null;

        try {
            while (position < totalLength) {
                const end = Math.min(position + CHUNK_SIZE, totalLength);
                const chunk = base64Data.substring(position, end);
                const isLastChunk = end >= totalLength;

                const result = await uploadChunkedFile({
                    fileName: file.name,
                    base64Data: chunk,
                    contentType: file.fileType,
                    docType: file.docType,
                    parentId: parentId,
                    uploadSessionId: uploadSessionId,
                    isLastChunk: isLastChunk,
                    contentVersionId: contentVersionId
                });

                if (result) {
                    contentVersionId = result;
                }

                position = end;
            }

            return 'Success'; // or just `return;` if you don't want to explicitly return a promise
        } catch (error) {
            console.error('Chunk Upload Error:', error);
            return 'Error'; // or just `throw error;`
        }

    }


    async uploadFiles(incidentId) {
        this.totalFileSize = this.uploadedImages.length;
        this.uploadedFileCount = 0;
        if (this.uploadedImages.length > 0) {
            try {

                for (const file of this.uploadedImages) {
                    file.uploadSessionId = `${file.name}_${Date.now()}_${Math.random().toString(36).substring(2, 15)}`;

                    const formattedDate = new Date().toLocaleString('en-GB', {
                        hour12: false
                    }).replace(',', '').replace(/\//g, '-').replace(':', '-').replace(':', '-').replace(' ', '_') + '-' + new Date().getMilliseconds();
                    const fileName = 'Incident_' + formattedDate;

                    if (file.isImage) {
                        await saveUplodededFiles({
                            parentId: incidentId,
                            fileName: fileName,
                            base64Data: file.base64Data,
                            contentType: file.fileType,
                            docType: file.docType
                        });
                    } else {
                        var fileresult = await this.uploadFileInChunks(file, incidentId);
                        if (fileresult == 'Error') {
                            this.showToast('Error while uploading an Incident files', error.body.message, 'error');
                            this.isSuccessOpenModal = false;
                            this.isFooterDisable = false;
                            this.isLoading = false;
                        }
                    }
                    console.log(`Uploaded: ${file.name}`);
                    this.uploadedFileCount++;
                }
                if (this.uploadedFileCount == this.totalFileSize && this.errorInFileUpload == false) {
                    if (this.withDeduction) {
                        this.callWithDeductionModal();
                    } else {
                        this.isConfirmationModalOpen = false;
                        this.isIncidentInputDetailsModal = false;
                        this.isSuccessOpenModal = true;
                        this.isFooterDisable = false;
                    }
                    const selectEvent = new CustomEvent('newincidentrecord', {
                        detail: this.incidentId
                    });
                    this.dispatchEvent(selectEvent);
                    this.isLoading = false;
                }

            } catch (error) {
                this.uploadedImages = [];
                console.error('Error in handleUpload:', error);
            }
        }
    }

    handleSubmit(event) {
        this.isLoading = true;
        const buttonType = event.currentTarget.dataset.btnType;
        if (buttonType == 'WithDeduction') {
            this.withDeduction = true;
        } else {
            this.withDeduction = false;
        }
        this.checkValidation();
        if (this.allDataValid) {

            createIncident({
                    incidentDetailsJson: JSON.stringify(this.incidentDetails),
                    contactId: this.contactId,
                    recordId: this.recordId,
                    withDeduction: this.withDeduction
                })
                .then(result => {
                    if (result.error) {
                        this.showToast('Error while creating an Incident', result.error, 'error');
                        this.isLoading = false;
                        this.isFooterDisable = false;
                        return;
                    }
                    this.incidentId = result.incidentId;
                    this.incidentname = result.incidentName;
                    this.incidentObject = {
                        Id: result.incidentId,
                        Name: result.incidentName,
                        DepotId: this.incidentDetails.depot,
                        EndUserId: this.incidentDetails.endUser,
                        IncidentType: this.incidentDetails.type
                    };
                    if (this.uploadedImages.length > 0) {
                        this.uploadFiles(this.incidentId);
                    } else {
                        if (this.withDeduction) {
                            this.callWithDeductionModal();
                        } else {
                            this.isCreateDeduction = false;
                            this.isIncidentInputDetailsModal = false;
                            this.isSuccessOpenModal = true;
                        }
                        const selectEvent = new CustomEvent('newincidentrecord', {
                            detail: this.incidentId
                        });
                        this.dispatchEvent(selectEvent);
                        this.isLoading = false;
                    }

                })
                .catch(error => {
                    console.error('Error while Creating an Incident-->', error);
                    this.showToast('Error while Creating an Incident', error.body, 'error');
                    this.isSuccessOpenModal = false;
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

    handleCloseNewDeduction() {
        this.isCreateDeduction = false;
        this.dispatchEvent(new CustomEvent('calldeductionlog', {}));
    }

    callWithDeductionModal() {
        this.isCreateDeduction = true;
        this.isIncidentInputDetailsModal = false;
    }

    showErrorToast(message) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Error',
            message: message,
            variant: 'error'
        }));
    }

    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(evt);
    }

}