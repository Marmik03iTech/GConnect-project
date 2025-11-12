import {
    LightningElement,
    api,
    track,
    wire
} from 'lwc';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';
import {
    ShowToastEvent
} from 'lightning/platformShowToastEvent';
import getMultiplePicklistValues from '@salesforce/apex/ConnectAppController.getMultiplePicklistValues';
import getEvidenceViaIncidentId from '@salesforce/apex/IncidentController.getEvidenceViaIncidentId';
import getAssociateEndUserWithApp from '@salesforce/apex/IncidentController.getAssociateEndUserWithApp';
import getAssocDepotWithAppEndUser from '@salesforce/apex/IncidentController.getAssocDepotWithAppEndUser';
import deleteExistingEvidenceDoc from '@salesforce/apex/IncidentController.deleteExistingEvidenceDoc';
import updateIncidents from '@salesforce/apex/IncidentController.updateIncidents';
import saveUplodededFiles from '@salesforce/apex/ImageUploaderController.saveUplodededFiles';
import uploadChunkedFile from '@salesforce/apex/ImageUploaderController.uploadChunkedFile';

export default class GConnectViewEditIncident extends LightningElement {

    @api incidentId;
    @api incidentData;
    @api viewModeEnabled;
    @api editModeEnabled;
    @api contactId;
    @api appId;
    @track type_option = [];
    @track updatedIncidentData = {};
    @track evidenceList = [];
    @track endUser_option = [];
    @track depot_option = [];
    @track uploadedImages = [];

    @track fileModuleError = '';
    @track isFileModuleError = false;

    @track isLoading = false;
    @track uploadedFileCount = 0;
    @track totalFileSize = 0;
    @track errorInFileUpload = false;
    @track dataSaveResult = 'SUCCESS';
    @track impageUpdateResult = null;

    @track editField = false;
    @track editCommentAndEvidence = false;
    @track viewField = false;

    @track crossIcon = `${HEADER_ICONS}/HeaderIcons/CrossIcon.png`;
    @track pdfIcon = `${HEADER_ICONS}/HeaderIcons/PDF.png`;

    // @wire(getEvidenceViaIncidentId, { incidentId: '$incidentId', docType: 'Incident' })
    // wiredEvidence({ error, data }) {
    //         if (data) {
    //             this.evidenceList = data.map(item => ({
    //             ...item,
    //             isDelete: false
    //         }));
    //     } else if (error) {
    //         console.error('Error in getting Evidence Images:', error);
    //     }
    // }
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

    constructor() {
        super();
    }

    connectedCallback() {
        if (this.viewModeEnabled) {
            this.editCommentAndEvidence = false;
            this.editField = false;
            this.viewField = false;
        } else if ((this.incidentData.Status__c == 'Auto-Accepted' || this.incidentData.Status__c == 'Accepted' || this.incidentData.Status__c == 'Decline') && this.editModeEnabled) {
            this.editCommentAndEvidence = true;
            this.editField = false;
            this.viewField = true;
        } else {
            this.editCommentAndEvidence = true;
            this.editField = true;
            this.viewField = false;
        }

        this.loadEvidence();
        this.updatedIncidentData = {
            ...this.incidentData
        };
        const style = document.createElement('style');
        style.innerText = `
                .inputbold lightning-input label  {
                    font-weight: bold !important;
                    color:var(--color-primary) !important;
                    font-size: 13px !important;
                }   
                .inputbold lightning-textarea label {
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
            `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 100);

        if (this.incidentData.Driver__c) {
            getAssociateEndUserWithApp({
                    recordId: this.appId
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
            this.getRelatedDepotData(this.incidentData.End_User__r.Id);

        }

    }

    loadEvidence() {
        this.evidenceList = [];
        getEvidenceViaIncidentId({
                incidentId: this.incidentId,
                docType: 'Incident'
            })
            .then(data => {
                this.evidenceList = data.map(item => ({
                    ...item,
                    isDelete: false
                }));
            })
            .catch(error => {
                console.error('Error in getting Evidence Images:', error);
            });
    }

    closeIncidentModal() {
        this.viewModeEnabled = false;
        this.editModeEnabled = false;
        const eventCloseModal = new CustomEvent('callclosemethod');
        this.dispatchEvent(eventCloseModal);
        const selectEvent = new CustomEvent('newincidentrecord', {
            detail: this.incidentId
        });
        this.dispatchEvent(selectEvent);
        this.isLoading = false;
    }

    handleEditIncident(event) {
        this.loadEvidence();
        this.viewModeEnabled = false;
        this.editModeEnabled = true;
        this.updatedIncidentData = {
            ...this.incidentData
        };
    }

    getRelatedDepotData(endUserId) {
        getAssocDepotWithAppEndUser({
                recordId: this.appId,
                endUserId: endUserId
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
    }

    handleInputChange(event) {
        const fieldName = event.target.name;
        const fieldValue = event.target.value;
        if (fieldName === 'incidentDate') {
            if (!fieldValue) {
                event.target.setCustomValidity('This field cannot be empty.');
            } else {
                const selectedDate = new Date(fieldValue);
                const today = new Date();
                if (selectedDate > today) {
                    event.target.setCustomValidity('Future dates are not allowed.');
                } else {
                    event.target.setCustomValidity('');
                }
            }
            event.target.reportValidity();
            if (!event.target.checkValidity()) {
                event.target.focus();
            }

        } else if (fieldName === 'endUser') {
            if (fieldValue != null) {
                this.getRelatedDepotData(fieldValue);
                this.template.querySelector('.depotIncident').value = null;
                if (this.updatedIncidentData.hasOwnProperty('depot') || this.incidentData.hasOwnProperty('depot')) {
                    delete this.updatedIncidentData.depot;
                    delete this.incidentData.depot;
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
        this.updatedIncidentData[fieldName] = fieldValue;
        this.incidentData = this.updatedIncidentData;
    }

    handleSaveIncident() {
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

        const childComp = this.template.querySelector('c-g-connect-evidence-upload');
        if (childComp) {
            const fileData = childComp.getEvidenceFiles();
            if (fileData) {
                if (fileData.evidenceFiles.length > 0) {
                    this.uploadedImages = fileData.evidenceFiles;
                    this.isFileModuleError = false;
                } else {
                    this.uploadedImages = [];
                }
            } else {
                console.error('No data returned from child component');
            }
        }

        let visibleEvidenceList = this.evidenceList && this.evidenceList.length > 0 ? this.evidenceList.filter(item => item.isDelete === false) : [];
        const totalCountDocuments = (this.uploadedImages.length > 0 ? this.uploadedImages.length : 0) + (visibleEvidenceList.length > 0 ? visibleEvidenceList.length : 0);

        // if(totalCountDocuments == 0 ){
        //     this.fileModuleError = 'Please! upload evidence files.';
        //     this.isFileModuleError = true;  
        //     return;
        // }
        if (totalCountDocuments > 5) {
            this.showToast('Error', 'You can only upload up to 5 files.', 'error');
            return;
        }
        if (!allValid) {
            if (firstInvalidField) {
                firstInvalidField.scrollIntoView({ behavior: 'smooth', block: 'center' });
                requestAnimationFrame(() => {
                    firstInvalidField.focus();
                });
            }
            return;
        }
        this.isLoading = true;
        this.updateIncidentAndFiles();


    }

    async updateIncidentAndFiles() {
        try {
            // 1. Update Incident
            const result = await updateIncidents({
                incidentIds: this.incidentId,
                incidentUpdateData: JSON.stringify(this.incidentData),
                applicationId: this.appId
            });

            if (result === 'SUCCESS') {
                this.dataSaveResult = result;
            } else {
                this.showToast('Error', 'Error while updating the Incident: ' + result, 'error');
                return; // stop execution if update failed
            }

            // 2. Delete Existing Files
            await deleteExistingEvidenceDoc({
                recordId: this.incidentId,
                fileList: JSON.stringify(this.evidenceList)
            });

            // 3. Upload New Files
            if (this.uploadedImages.length > 0) {
                await this.uploadFiles(this.incidentId);
            } else {
                this.closeIncidentModal();
                this.showToast('Success', 'Incident updated successfully', 'success');
            }


        } catch (error) {
            console.error('Error in processing:', error);
            this.showToast('Error', 'Something went wrong: ' + error, 'error');
        }
    }

    handleRemoveFile(event) {
        const fileIndex = event.target.dataset.index;
        let updatedEvidenceList = [...this.evidenceList];
        if (updatedEvidenceList[fileIndex]) {
            updatedEvidenceList[fileIndex].isDelete = true;
        }
        this.evidenceList = updatedEvidenceList;
    }

    handleDeleteFile(event) {
        const { index, id } = event.detail;
        console.log('Delete requested for index:', index, 'and id:', id);
        // You can now remove it from your parent evidenceList
        let updatedEvidenceList = [...this.evidenceList];
        if (updatedEvidenceList[index]) {
            updatedEvidenceList[index].isDelete = true;
        }
        this.evidenceList = [...updatedEvidenceList];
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
                            this.isLoading = false;
                        }
                    }
                    console.log(`Uploaded: ${file.name}`);
                    this.uploadedFileCount++;
                }
                if (this.uploadedFileCount == this.totalFileSize && this.errorInFileUpload == false) {
                    this.impageUpdateResult = 'SUCCESS';
                }
            } catch (error) {
                this.uploadedImages = [];
                console.error('Error in handleUpload:', error);
            }
        }
        if ((this.totalFileSize > 0 && this.impageUpdateResult == 'SUCCESS') || this.dataSaveResult == 'SUCCESS') {
            this.closeIncidentModal();
            this.showToast('Success', 'Incident updated successfully', 'success');
        }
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
            return 'Success';
        } catch (error) {
            console.error('Chunk Upload Error:', error);
            return 'Error';
        }

    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    }

}