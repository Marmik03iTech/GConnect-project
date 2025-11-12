// getContentVersionById.js
import { LightningElement, api, wire } from 'lwc';
import { getRecord,createRecord } from 'lightning/uiRecordApi';

const FIELDS = ['ContentVersion.Title', 'ContentVersion.ContentDocumentId','ContentVersion.VersionData'];

export default class GetContentVersionById extends LightningElement {
    @api recordId;
    contentVersion;
		accountId='0012600002GjNLFAA3'

    @wire(getRecord, { recordId: '06826000002lhXXAAY', fields: FIELDS })
    wiredContentVersion({ error, data }) {
        if (data) {
            this.contentVersion = { data };
            this.error = undefined;
						
							// Prepare the file data for upload
						const fileData = {
								Title: 'My Uploaded File',
								PathOnClient: 'MyUploadedFile.pdf', // Example file name
								VersionData: this.contentVersion.data.fields.VersionData.value
						};

						// Create the ContentVersion record
						createRecord({ apiName: 'ContentVersion', fields: fileData })
								.then(result => {
										// Handle success
										console.log('ContentVersion record created: ', result);
								})
								.catch(error => {
										// Handle error
										console.error('Error creating ContentVersion record: ', error);
								});

        } else if (error) {
            this.contentVersion = { error: error.body.message };
            this.error = error;
        }
    }
		fileUploadChange(e){
				console.log('@@file');
		}
		
		
}